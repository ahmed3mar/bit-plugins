---
description: Show this project's cross-thread memory, and optionally tidy it
argument-hint: [tidy]
---
Resolve the file's path: run `${CLAUDE_PLUGIN_ROOT}/scripts/memory-path.sh`.

- If it doesn't exist or is empty, say so (with the path it would use) and stop.
- Otherwise show its full contents and its path.

Then, unless `$ARGUMENTS` is `tidy`:

Offer to tidy it — merge duplicate or near-duplicate lines, drop facts that are stale or no longer true, and keep it to roughly 200 lines. **Ask before rewriting**; show what you'd change (as a diff or a clear before/after) and wait for a yes. Only write the file after they agree.

When `$ARGUMENTS` is `tidy`, skip the question: do the same tidy pass straight away, show what changed, then write the file.

Follow the `memory` skill's format and limits (one `- ` fact per line, lasting facts only) and never introduce anything that looks like a secret while tidying.
