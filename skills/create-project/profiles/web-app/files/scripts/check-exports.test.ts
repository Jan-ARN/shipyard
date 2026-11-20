import { describe, expect, it } from "vitest";
import { parseModule } from "./check-exports.ts";

const usedFrom = (source: string) => Object.fromEntries(parseModule(source).uses.map((u) => [u.spec, u.names]));

describe("parseModule", () => {
  it("reads named, aliased, type and default imports by their exported name", () => {
    const source = `import Def, { a, b as c, type T } from "./x";\nimport type { U } from "./y";\nimport "./side.css";`;
    expect(usedFrom(source)).toEqual({ "./x": ["a", "b", "T", "default"], "./y": ["U"] });
  });

  it("counts only the members read off a namespace import", () => {
    expect(usedFrom(`import * as api from "./api";\napi.load(); api.save();`)).toEqual({ "./api": ["load", "save"] });
  });

  it("reads the names a dynamic import picks", () => {
    const source = [
      `const Tv = lazy(() => import("./tv").then((m) => ({ default: m.TvPage })));`,
      `const { startSync } = await import("./sync");`,
      `void import("./prefetch");`,
      `const mod = await import("./anything");`,
    ].join("\n");
    expect(usedFrom(source)).toEqual({ "./tv": ["TvPage"], "./sync": ["startSync"], "./prefetch": [], "./anything": "all" });
  });

  it("treats re-exports as uses and as declarations of the re-exported name", () => {
    const info = parseModule(`export { X as Picks } from "./picks";\nexport * from "./all";\nexport { default } from ".";`);
    expect(info.uses).toEqual([
      { spec: "./picks", names: ["X"] },
      { spec: ".", names: ["default"] },
    ]);
    expect(info.starFrom).toEqual(["./all"]);
    expect(info.declared.map((d) => d.name)).toEqual(["Picks", "default"]);
  });

  it("finds declarations with their line and ignores commented-out ones", () => {
    const source = `// export const gone = 1;\nexport async function load() {}\nexport type T = 1;\nexport default app;\nconst x = 1;\nexport { x as y };`;
    expect(parseModule(source).declared).toEqual([
      { name: "load", line: 2 },
      { name: "T", line: 3 },
      { name: "default", line: 4 },
      { name: "y", line: 6 },
    ]);
  });
});
