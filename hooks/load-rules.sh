#!/bin/bash
# SessionStart and SubagentStart: hand the always-on rules to Claude as session context. Skipped in
# repos where a remote matches an EXCLUDE_ORIGIN in the shipyard config (see README).
exec /usr/bin/python3 -c '
import json, pathlib, sys
root = pathlib.Path(sys.argv[1])
sys.dont_write_bytecode = True
sys.path.insert(0, str(root / "hooks"))
from excluded_repo import is_excluded_repo
try:
    event = json.load(sys.stdin)
except ValueError:
    event = {}
if not isinstance(event, dict):
    event = {}
# Rules still load when the guard cannot tell: they only shape code, and losing them silently is worse.
if is_excluded_repo(event.get("cwd"), when_unsure=False):
    sys.exit(0)
event_name = event.get("hook_event_name") or "SessionStart"
text = "\n\n".join(p.read_text() for p in sorted((root / "rules").glob("*.md")))
print(json.dumps({"hookSpecificOutput": {"hookEventName": event_name, "additionalContext": text}}))
' "${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"
