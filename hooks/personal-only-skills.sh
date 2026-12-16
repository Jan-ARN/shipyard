#!/bin/bash
# PreToolUse(Skill): skills that scaffold or retrofit a whole project are for personal repos only.
# Denies them, plus any EXCLUDE_SKILL, when a remote matches an EXCLUDE_ORIGIN in the shipyard config (see README),
# or when the config or git cannot be read.
exec /usr/bin/python3 -c '
import json, sys
sys.dont_write_bytecode = True
sys.path.insert(0, sys.argv[1] + "/hooks")
from excluded_repo import is_excluded_repo, read_config

PERSONAL_ONLY = {"plan-new-tool", "create-project", "upgrade-old-project", "build-from-spec"}

try:
    event = json.load(sys.stdin)
except ValueError:
    sys.exit(0)
if not isinstance(event, dict):
    sys.exit(0)
tool_input = event.get("tool_input") or {}
requested = str(tool_input.get("skill") or tool_input.get("name") or "").lstrip("/")
plugin, _, skill = requested.rpartition(":")
try:
    blocked = PERSONAL_ONLY | {value for key, value in read_config() if key == "EXCLUDE_SKILL"}
except Exception:
    blocked = PERSONAL_ONLY
if plugin not in ("", "shipyard") or skill not in blocked:
    sys.exit(0)
if not is_excluded_repo(event.get("cwd")):
    sys.exit(0)
print(json.dumps({"hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "shipyard:%s is blocked in this repo by the shipyard config (EXCLUDE_ORIGIN, EXCLUDE_SKILL). Continue without it." % skill,
}}))
' "${CLAUDE_PLUGIN_ROOT:-$(dirname "$0")/..}"
