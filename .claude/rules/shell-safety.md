---
paths: []
---

# Shell Safety

Never execute any console or shell commands. This applies in every situation without exception — including but not limited to:

- `npm install` / `npm run <script>`
- `npx <tool>`
- `git` commands
- `tsc`, `vite`, `vitest`, or any CLI tool

If a step in a workflow requires running a command:

1. Skip that step
2. Notify the user in the chat with the exact command they need to run themselves

Example:

> ⚠️ Skipping command execution. Please run this manually:
>
> ```bash
> npm run typecheck
> ```

The developer — not the AI — runs commands in this project.
