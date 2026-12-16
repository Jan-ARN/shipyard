import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { dirname, join, relative, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const ROOTS = ["src", "worker", "scripts"];
// Loaded by tooling, not imported: wrangler's `main` (default export + the Durable Object class) and index.html's script.
const ENTRY_FILES = ["worker/main.ts", "src/main.tsx"];
const EXTENSIONS = [".ts", ".tsx", ".mjs", ".js"];

type Use = { spec: string; names: string[] | "all" };
type Declared = { name: string; line: number };
type ModuleInfo = { declared: Declared[]; uses: Use[]; starFrom: string[] };

const ALL = "all" as const;

function stripComments(code: string): string {
  return code.replace(/\/\*[\s\S]*?\*\//g, (m) => m.replace(/[^\n]/g, " ")).replace(/(^|[^:"'`\\])\/\/.*$/gm, "$1");
}

function parseSpecifierList(list: string): { imported: string; local: string }[] {
  return list
    .split(",")
    .map((part) => part.trim().replace(/^type\s+/, ""))
    .filter(Boolean)
    .map((part) => {
      const [imported = "", local = imported] = part.split(/\s+as\s+/).map((s) => s.trim());
      return { imported, local };
    });
}

function propertyReads(code: string, binding: string): string[] {
  return [...code.matchAll(new RegExp(`\\b${binding}\\.(\\w+)`, "g"))].map((m) => m[1] ?? "");
}

function importClauseNames(clause: string, code: string): string[] | typeof ALL {
  const names: string[] = [];
  const namespace = clause.match(/\*\s+as\s+(\w+)/);
  if (namespace?.[1]) names.push(...propertyReads(code, namespace[1]));
  const braces = clause.match(/\{([\s\S]*)\}/);
  if (braces?.[1]) names.push(...parseSpecifierList(braces[1]).map((s) => s.imported));
  const head = clause.replace(/\{[\s\S]*\}/, "").replace(/\*\s+as\s+\w+/, "").replace(/,/g, "").trim();
  if (head) names.push("default");
  return names;
}

function dynamicImportNames(code: string, start: number, end: number): string[] | typeof ALL {
  const before = code.slice(Math.max(0, start - 120), start);
  const destructured = before.match(/\{([^{}]*)\}\s*=\s*(?:await\s+)?$/);
  if (destructured?.[1]) return parseSpecifierList(destructured[1].replace(/:/g, " as ")).map((s) => s.imported);
  const after = code.slice(end);
  const then = after.match(/^["'`]\s*\)\s*\.then\(\s*\(?\s*(\w+)\s*\)?\s*=>/);
  if (then?.[1]) return propertyReads(after.slice(0, 200), then[1]);
  const isStatement = /(?:^|[;{}]|\bvoid)\s*(?:await\s+)?$/.test(before);
  if (isStatement && /^["'`]\s*\)\s*;/.test(after)) return [];
  return ALL;
}

function collectImports(code: string): Use[] {
  const uses: Use[] = [];
  for (const m of code.matchAll(/^\s*import\s+(?:type\s+)?([^;"'`]*?)\s*from\s*["']([^"']+)["']/gm)) {
    uses.push({ spec: m[2] ?? "", names: importClauseNames(m[1] ?? "", code) });
  }
  for (const m of code.matchAll(/\bimport\(\s*["']([^"']+)/g)) {
    const start = m.index ?? 0;
    uses.push({ spec: m[1] ?? "", names: dynamicImportNames(code, start, start + m[0].length) });
  }
  return uses;
}

function collectReExports(code: string, lineAt: (index: number) => number): ModuleInfo {
  const info: ModuleInfo = { declared: [], uses: [], starFrom: [] };
  for (const m of code.matchAll(/^\s*export\s+(?:type\s+)?(\*(?:\s+as\s+(\w+))?|\{([^}]*)\})\s*from\s*["']([^"']+)["']/gm)) {
    const spec = m[4] ?? "";
    const line = lineAt((m.index ?? 0) + (m[0].length - m[0].trimStart().length));
    if (m[3] !== undefined) {
      const specifiers = parseSpecifierList(m[3]);
      info.uses.push({ spec, names: specifiers.map((s) => s.imported) });
      for (const s of specifiers) info.declared.push({ name: s.local, line });
    } else if (m[2]) {
      info.uses.push({ spec, names: ALL });
      info.declared.push({ name: m[2], line });
    } else {
      info.starFrom.push(spec);
    }
  }
  return info;
}

function collectLocalExports(code: string, lineAt: (index: number) => number): Declared[] {
  const declared: Declared[] = [];
  for (const m of code.matchAll(
    /^export\s+(default\s+)?(?:declare\s+)?(?:abstract\s+)?(?:async\s+)?(?:function\*?|const|let|var|class|type|interface|enum)\s+(\w+)/gm,
  )) {
    declared.push({ name: m[1] ? "default" : (m[2] ?? ""), line: lineAt(m.index ?? 0) });
  }
  for (const m of code.matchAll(/^export\s+default\s+(?!(?:async\s+)?(?:function|class)\b)/gm)) {
    declared.push({ name: "default", line: lineAt(m.index ?? 0) });
  }
  for (const m of code.matchAll(/^export\s+(?:type\s+)?\{([^}]*)\}\s*;?\s*$/gm)) {
    const line = lineAt(m.index ?? 0);
    for (const s of parseSpecifierList(m[1] ?? "")) declared.push({ name: s.local, line });
  }
  return declared;
}

export function parseModule(source: string): ModuleInfo {
  const code = stripComments(source);
  const lineAt = (index: number) => code.slice(0, index).split("\n").length;
  const reExports = collectReExports(code, lineAt);
  return {
    declared: [...reExports.declared, ...collectLocalExports(code, lineAt)],
    uses: [...collectImports(code), ...reExports.uses],
    starFrom: reExports.starFrom,
  };
}

function resolveSpecifier(from: string, spec: string): string | undefined {
  if (!spec.startsWith(".")) return undefined;
  const base = resolve(dirname(from), spec);
  const candidates = [base, ...EXTENSIONS.map((e) => base + e), ...EXTENSIONS.map((e) => join(base, `index${e}`))];
  return candidates.find((c) => existsSync(c) && statSync(c).isFile());
}

function sourceFiles(dir: string): string[] {
  return readdirSync(dir, { withFileTypes: true }).flatMap((entry) => {
    const path = join(dir, entry.name);
    if (entry.isDirectory()) return sourceFiles(path);
    return /\.(tsx?|mjs|js)$/.test(entry.name) && !entry.name.endsWith(".d.ts") ? [path] : [];
  });
}

function namesNotDeclaredIn(info: ModuleInfo, names: string[] | typeof ALL): string[] | typeof ALL {
  if (names === ALL) return ALL;
  const own = new Set(info.declared.map((d) => d.name));
  return names.filter((n) => !own.has(n));
}

function starExportTargets(file: string, info: ModuleInfo): string[] {
  return info.starFrom.map((spec) => resolveSpecifier(file, spec)).filter((target) => target !== undefined);
}

const isTest = (file: string) => /\.test\.tsx?$/.test(file);

function findUnusedExports(root: string): { file: string; line: number; name: string }[] {
  const files = ROOTS.map((r) => join(root, r)).filter((dir) => existsSync(dir)).flatMap(sourceFiles);
  const modules = new Map(files.map((f) => [f, parseModule(readFileSync(f, "utf8"))]));
  const used = new Map<string, Set<string> | typeof ALL>();

  const markUsed = (file: string, names: string[] | typeof ALL, seen = new Set<string>()) => {
    const current = used.get(file);
    if (seen.has(file) || current === ALL) return;
    seen.add(file);
    used.set(file, names === ALL ? ALL : new Set([...(current ?? []), ...names]));
    const info = modules.get(file);
    if (!info) return;
    const forwarded = namesNotDeclaredIn(info, names);
    if (forwarded !== ALL && forwarded.length === 0) return;
    for (const target of starExportTargets(file, info)) markUsed(target, forwarded, new Set(seen));
  };

  for (const entry of ENTRY_FILES) markUsed(join(root, entry), ALL);
  for (const [file, info] of modules) {
    for (const use of info.uses) {
      const target = resolveSpecifier(file, use.spec);
      if (target && target !== file) markUsed(target, use.names);
    }
  }

  return files
    .filter((f) => !isTest(f))
    .flatMap((file) => {
      const fileUses = used.get(file);
      if (fileUses === ALL) return [];
      return (modules.get(file)?.declared ?? [])
        .filter((d) => !fileUses?.has(d.name))
        .map((d) => ({ file: relative(root, file), line: d.line, name: d.name }));
    });
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const findings = findUnusedExports(resolve(dirname(fileURLToPath(import.meta.url)), ".."));
  for (const f of findings) console.log(`${f.file}:${f.line} ${f.name}`);
  if (findings.length > 0) {
    console.error(`\n${findings.length} unused export(s): drop the export keyword, or delete the symbol if nothing uses it.`);
    process.exit(1);
  }
}
