---
description: Save one lasting lesson about this project to its cross-thread memory
argument-hint: <fact>
---
Save `$ARGUMENTS` as one fact in this project's memory file, for later threads to read.

If `$ARGUMENTS` is empty, ask what to remember and stop.

0. If `bit cloud memory add` is available and signed in (it prints an error when not), run `bit cloud memory add --project . "$ARGUMENTS"` instead of the steps below — Bit Cloud dedupes it, shares it with this project's cloud agents, and syncs it back to `CLOUD.md` next to the local file. Confirm what it printed and stop. Otherwise (no `bit`, signed out, or it failed), use the local file:
1. Resolve the file's path: run `${CLAUDE_PLUGIN_ROOT}/scripts/memory-path.sh`. `mkdir -p` its parent directory.
2. Refuse (and say why, without repeating the secret-looking text back) if `$ARGUMENTS` looks like a password, token, API key, private key, or a connection string with credentials in it — anything that shouldn't leave this machine. Point at the memory skill's "Secrets" section and stop.
3. If the file already has an exact match for this line (ignoring the leading `- `), say so and stop — no duplicate.
4. Otherwise append it as one line: `- $ARGUMENTS`.
5. Confirm with the file's path, e.g. "Remembered, in `~/.bit/memory/<key>/MEMORY.md`."

Keep this to one short, lasting fact — not task state, not anything already in `AGENTS.md`. See the `memory` skill for the full guidance on what belongs here.
