#!/bin/bash
# PreToolUse(Bash, if git commit): reminds Claude to trim code changes before committing them.
# It never allows or denies: an unattended build must not stall on a prompt.
exec /usr/bin/python3 -c '
import json, re, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1] + "/hooks")
from excluded_repo import is_excluded_repo

try:
    event = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
if not isinstance(event, dict):
    sys.exit(0)
# `commit` as the subcommand, after any global options such as `-c key=value` or `-C path`.
command = str((event.get("tool_input") or {}).get("command") or "")
if not re.search(r"\bgit(?:\s+-[cC]\s+\S+|\s+--?[\w-]+(?:=\S+)?)*\s+commit\b", command):
    sys.exit(0)
if is_excluded_repo(event.get("cwd"), when_unsure=False):
    sys.exit(0)
print(json.dumps({"hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "shipyard: if this commit changes code and less-code and then remove-slop-comments have not run on that change, run them now and commit what they change.",
}}))
' "${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"
