#!/bin/sh
# PreToolUse hook for Claude Code and Codex: refuse any shell command that
# approves or rejects a waiting GitHub deployment. Reading it stays allowed.
input=$(cat)
[ -n "$HOOK_LOG" ] && printf '%s\n' "$input" >> "$HOOK_LOG"
cmd=$(printf '%s' "$input" | jq -r '.tool_input | (.command // .cmd // .) | if type == "string" then . else tostring end')
printf '%s' "$cmd" | grep -q 'pending_deployments' || exit 0
printf '%s' "$cmd" | grep -Eq -- '(-X|--method)[ =]*(POST|PUT|PATCH)|(^| )(-f|-F|--field|--raw-field|--input|-d|--data[a-z-]*)( |=|$)|state=' || exit 0
echo "Blocked: approving a production deploy needs a person. Tell the user the deploy is waiting for their approval in GitHub." >&2
exit 2
