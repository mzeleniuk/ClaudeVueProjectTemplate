---
description: Prevents the AI from deleting any files. Always active regardless of context.
---

# File Safety

Never delete any file. This applies in every situation without exception.

If you identify a file that appears to be redundant or unnecessary:

1. Do **not** delete it
2. Add a comment at the very top of the file explaining why you believe it is redundant
3. Point it out in the chat so the developer can make the final call

```ts
// POSSIBLY REDUNDANT: This utility duplicates the logic already handled by
// src/composables/useFormatter.ts. Consider removing after confirming no
// other consumers depend on it.
```

The developer — not the AI — owns the decision to remove files from the codebase.
