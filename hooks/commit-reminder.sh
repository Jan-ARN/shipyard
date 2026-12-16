#!/bin/bash
# PreToolUse(Bash, if git commit): reminds the build to trim a finished feature before committing it.
# Only in shipyard projects (SPEC.md at the repo root) that are not excluded in the shipyard config.
# It never allows or denies: an unattended build must not stall on a prompt.
exec /usr/bin/python3 -c '
import json, pathlib, subprocess, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1] + "/hooks")
from excluded_repo import is_excluded_repo

try:
    event = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
cwd = event.get("cwd") or "."
if "git commit" not in str((event.get("tool_input") or {}).get("command") or ""):
    sys.exit(0)
top = subprocess.run(["git", "-C", cwd, "rev-parse", "--show-toplevel"], capture_output=True, text=True).stdout.strip()
if not top or not (pathlib.Path(top) / "SPEC.md").is_file() or is_excluded_repo(cwd):
    sys.exit(0)
print(json.dumps({"hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "shipyard: if this commit finishes a feature and less-code and then remove-slop-comments have not run on its change, run them now and commit what they change.",
}}))
' "${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"
