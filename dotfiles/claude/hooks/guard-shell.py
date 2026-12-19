#!/usr/bin/env python3
"""Claude Code PreToolUse Bash guard: blocks git push, rm -rf, and sudo."""
import json
import re
import sys

GIT_PUSH = re.compile(
    r'(?:^|[\s;&|(`"\'])(?:\S*/)?git'
    r'(?:\s+(?:-[Cc]\s+\S+|--[a-z-]+(?:=\S+)?|-[a-zA-Z]))*'
    r'\s+push(?=$|[\s;&|)`"\'])'
)
RM_CMD = re.compile(r'(?:^|[\s;&|(`"\'=])(?:\S*/)?rm\s+([^;&|\n`)]+)')
SUDO_CMD = re.compile(r'(?:^|[\s;&|(`"\'=])(?:\S*/)?sudo(?=$|[\s;&|)`"\'])')


def deny(reason: str) -> None:
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "deny",
            "permissionDecisionReason": f"Blocked by shell guard: {reason}. Do not attempt workarounds.",
        }
    }))
    sys.exit(0)


def is_rm_rf(cmd: str) -> bool:
    for m in RM_CMD.finditer(cmd):
        has_r = has_f = False
        for raw in m.group(1).split():
            tok = raw.strip("\"'")
            if tok == "--":
                break
            if tok == "--recursive":
                has_r = True
            elif tok == "--force":
                has_f = True
            elif tok.startswith("-") and not tok.startswith("--"):
                flags = tok[1:]
                has_r = has_r or ("r" in flags or "R" in flags)
                has_f = has_f or ("f" in flags)
        if has_r and has_f:
            return True
    return False


try:
    payload = json.load(sys.stdin)
    tool_input = payload.get("tool_input") if isinstance(payload, dict) else None
    command = tool_input.get("command", "") if isinstance(tool_input, dict) else ""
    if not isinstance(command, str):
        deny("invalid tool_input.command payload")
except Exception:
    deny("unparseable hook payload")

if GIT_PUSH.search(command):
    deny("git push is forbidden")
if is_rm_rf(command):
    deny("rm -rf is forbidden")
if SUDO_CMD.search(command):
    deny("sudo is forbidden")

sys.exit(0)
