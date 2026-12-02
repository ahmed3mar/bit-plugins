# memory

Per-project lessons that carry across threads — a skill, two commands and one hook, no program.

Every new Bit thread starts from scratch today: a lesson learned in an earlier thread of the same project (how to run the tests, a flaky command, "don't touch X") is lost unless someone writes it into `AGENTS.md` by hand. This plugin gives each project a small, append-only memory file that every new thread sees automatically.

## What it does

- `/remember <fact>` appends one lesson to the project's memory file.
- `/memory` shows the file and offers to tidy it (merge duplicates, drop stale lines, keep it short); `/memory tidy` tidies without asking.
- A `UserPromptSubmit` hook (and `SessionStart`, where the runtime supports it) injects the file once per thread, as `additionalContext`, so the agent knows it without being told.

## Where the file lives

One file per project, keyed by its git remote (or its path, with no remote): `~/.bit/memory/<project key>/MEMORY.md`. `scripts/memory-path.sh` computes the key the same way for the commands and the hook, so they never disagree. The file lives outside the repo — nothing it holds is ever committed or pushed.

## Turning it on

Off by default. Enable it per project in Settings → Plugins, or in the project's `enabledPlugins`:

```json
{ "enabledPlugins": ["memory@bit"] }
```

## Limits

- About 200 lines, one lasting fact per `- ` line — the same shape and limit as the assistant plugin's `MEMORY.md`.
- The hook caps what it injects to 200 lines and 8 KB; if the file is bigger, it injects a truncated, trimmed-to-whole-lines copy and a note to run `/memory` to tidy it.
- The hook drops lines that look like secrets (passwords, tokens, API keys, private key headers, cloud/VCS tokens, long base64/hex blobs) before injecting anything.
- It injects at most once per thread (tracked by a session marker) and never fails the prompt — on any error, or when the file is missing or empty, it exits quietly with no output.

## Bit Cloud

The skill and both commands load on a Bit Cloud worker, and `/remember`/`/memory` work there too. But `~/.bit/memory` lives on the worker's disk, which doesn't outlive the task — nothing written during a Bit Cloud run is there for the next one. Syncing project memory through Bit Cloud is a follow-up idea, not built here.

## Testing

```bash
bash plugins/memory/tests/inject_test.sh
```
