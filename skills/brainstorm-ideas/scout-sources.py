#!/usr/bin/python3
# Prints what the idea scout may read: personal repos with their recent commits, then work titles if the
# config names them. The scout itself has no shell, so excluded repos never reach it.
import os, pathlib, subprocess, sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / "hooks"))
from excluded_repo import is_excluded_repo, read_config

config = dict(read_config())
projects_dir = pathlib.Path(os.path.expanduser(config.get("PROJECTS_DIR") or str(pathlib.Path.cwd().parent)))

print("# Personal projects")
for folder in sorted(p for p in projects_dir.iterdir() if (p / ".git").exists()):
    if is_excluded_repo(str(folder)):
        continue
    log = subprocess.run(["git", "-C", str(folder), "log", "--oneline", "-20"], capture_output=True, text=True)
    print(f"\n## {folder}\n{log.stdout.strip()}")

searches = []
if config.get("WORK_GH_OWNER"):
    searches.append(["prs", "--author=@me", f"--owner={config['WORK_GH_OWNER']}"])
if config.get("WORK_ISSUES_REPO"):
    searches.append(["issues", f"--repo={config['WORK_ISSUES_REPO']}", "--assignee=@me"])
if searches:
    print("\n# Work titles")
for search in searches:
    command = ["gh", "search", *search, "--sort=updated", "--limit=20", "--json=title", "--jq=.[].title"]
    try:
        result = subprocess.run(command, capture_output=True, text=True, timeout=30)
        print(result.stdout.strip() if result.returncode == 0 else f"(skipped: {result.stderr.strip()[:200]})")
    except (OSError, subprocess.TimeoutExpired) as error:
        # gh may be missing, or locked and waiting for Touch ID; the portrait works without work themes.
        print(f"(skipped: {error})")
