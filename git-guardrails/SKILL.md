---
name: git-guardrails
description: Set up Cursor hooks to block dangerous git commands (push, reset --hard, clean, branch -D, etc.) before they execute. Use when user wants to prevent destructive git operations, add git safety hooks, or block git push/reset in Cursor.
---

# Setup Git Guardrails

Sets up a `beforeShellExecution` hook that intercepts and blocks dangerous git commands before the Cursor agent executes them.

## What Gets Blocked

- `git push` (all variants including `--force`)
- `git reset --hard`
- `git clean -f` / `git clean -fd`
- `git branch -D`
- `git checkout .` / `git restore .`

When blocked, the agent sees a message that it does not have authority to run these commands.

## Steps

### 1. Ask scope

Ask the user: install for **this project only** (`.cursor/hooks.json`) or **all projects** (`~/.cursor/hooks.json`)?

### 2. Copy the hook script

The bundled script is at: [scripts/block-dangerous-git.sh](scripts/block-dangerous-git.sh)

Copy it to the target location based on scope:

- **Project**: `.cursor/hooks/block-dangerous-git.sh`
- **Global**: `~/.cursor/hooks/block-dangerous-git.sh`

Make it executable with `chmod +x`.

### 3. Add hook to Cursor config

Add to the appropriate hooks file. Cursor uses `hooks.json` with `"version": 1`. Project hooks run from the project root.

**Project** (`.cursor/hooks.json`):

```json
{
  "version": 1,
  "hooks": {
    "beforeShellExecution": [
      {
        "command": ".cursor/hooks/block-dangerous-git.sh"
      }
    ]
  }
}
```

**Global** (`~/.cursor/hooks.json`):

```json
{
  "version": 1,
  "hooks": {
    "beforeShellExecution": [
      {
        "command": "~/.cursor/hooks/block-dangerous-git.sh"
      }
    ]
  }
}
```

If the hooks file already exists, merge this entry into the existing `hooks.beforeShellExecution` array — don't overwrite other hooks.

### 4. Ask about customization

Ask if user wants to add or remove any patterns from the blocked list. Edit the copied script accordingly.

### 5. Verify

Run a quick test (Cursor sends `command`, `cwd`, `sandbox` on stdin):

```bash
echo '{"command":"git push origin main","cwd":"/tmp","sandbox":false}' | .cursor/hooks/block-dangerous-git.sh
```

Should exit with code 2, print a BLOCKED message to stderr, and optionally output JSON with `"permission": "deny"` and `agent_message` so the agent sees a clear explanation.
