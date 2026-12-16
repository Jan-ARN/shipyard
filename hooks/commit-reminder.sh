#!/bin/bash
# PreToolUse(Bash, if git commit): reminds Claude to trim code changes before committing them.
# It never allows or denies: an unattended build must not stall on a prompt.
exec /usr/bin/python3 -c '
import json, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1] + "/hooks")
import re
from excluded_repo import is_excluded_repo

try:
    event = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
# Also catches `git -c key=value commit`; hooks.json only narrows to commands starting with git.
if not re.search(r"\bgit\b.*\bcommit\b", str((event.get("tool_input") or {}).get("command") or "")):
    sys.exit(0)
if is_excluded_repo(event.get("cwd")):
    sys.exit(0)
print(json.dumps({"hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "shipyard: if this commit changes code and less-code and then remove-slop-comments have not run on that change, run them now and commit what they change.",
}}))
' "${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"
