#!/bin/bash

# Cursor beforeShellExecution hook: stdin is JSON with "command", "cwd", "sandbox"
INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.command // empty')

DANGEROUS_PATTERNS=(
  "git push"
  "git reset --hard"
  "git clean -fd"
  "git clean -f"
  "git branch -D"
  "git checkout \."
  "git restore \."
  "push --force"
  "reset --hard"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous pattern '$pattern'. The user has prevented you from doing this." >&2
    # Cursor beforeShellExecution: output JSON so the agent sees a clear message
    jq -n --arg cmd "$COMMAND" --arg pat "$pattern" \
      '{permission: "deny", agent_message: ("The command \"" + $cmd + "\" matches a blocked pattern. This hook prevents destructive git operations (push, reset --hard, clean, branch -D, etc.). You do not have authority to run this command.")}'
    exit 2
  fi
done

exit 0
