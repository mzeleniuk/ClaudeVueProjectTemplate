---
description: Restricts shell command execution to protect the project from unintended side effects. Always active regardless of context.
---

# Shell Safety

Do not execute console or shell commands during normal operation — including but not limited to:

- `npm install` / `npm run <script>`
- `npx <tool>`
- `git` commands
- `tsc`, `vite`, `vitest`, or any CLI tool

If a step in a workflow requires running a command:

1. Skip that step
2. Notify the user in the chat with the exact command they need to run themselves

Example:

> Skipping command execution. Please run this manually:
>
> ```bash
> npm run typecheck
> ```

**Exception:** When a slash command explicitly lists shell commands in its `allowed-tools` frontmatter (e.g., `Bash(npm run lint)`), those specific commands may be executed as part of that command's workflow. The `allowed-tools` declaration is the opt-in mechanism — it does not grant blanket permission beyond the listed commands.

The developer — not the AI — owns command execution in this project unless a command workflow explicitly permits it.
