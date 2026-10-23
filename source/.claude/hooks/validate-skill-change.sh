#!/bin/bash
# Claude Code PostToolUse hook: Advises running skill-test after skill file changes
# Fires when a primary skill or compatibility mirror is written or edited.
#
# Exit behavior:
#   exit 0 = advisory only (non-blocking)
#
# Input schema (PostToolUse for Write|Edit):
# { "tool_name": "Write", "tool_input": { "file_path": "...", "content": "..." } }

INPUT=$(cat)

# Parse file path -- use jq if available, fall back to grep
if command -v jq >/dev/null 2>&1; then
    FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
else
    FILE_PATH=$(echo "$INPUT" | grep -oE '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/"file_path"[[:space:]]*:[[:space:]]*"//;s/"$//')
fi

# Normalize path separators (Windows backslash to forward slash)
FILE_PATH=$(echo "$FILE_PATH" | sed 's|\\|/|g')

# `.agents/skills/` is authoritative; `.claude/skills/` is a compatibility mirror.
if ! echo "$FILE_PATH" | grep -qE '(^|/)\.(agents|claude)/skills/'; then
    exit 0
fi

# Extract the skill name from either supported tree.
SKILL_NAME=$(echo "$FILE_PATH" | grep -oE '\.(agents|claude)/skills/[^/]+' | sed -E 's|\.(agents|claude)/skills/||')

if [ -z "$SKILL_NAME" ]; then
    exit 0
fi

echo "=== Skill Modified: $SKILL_NAME ===" >&2
echo "Run /skill-test or: powershell -NoProfile -ExecutionPolicy Bypass -File .agents/skills/skill-test/scripts/Test-SkillTree.ps1" >&2
echo "Keep .claude/skills as an exact compatibility mirror of .agents/skills." >&2
echo "====================================" >&2

exit 0
