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

## Bit Cloud and Bit

- Signed in to Bit Cloud, `/remember` saves through `bit cloud memory add --project .`: the cloud dedupes it, gives it to this project's cloud agents, and `bit` sync writes the cloud copy to `CLOUD.md` next to `MEMORY.md`. The hook injects both files.
- Inside Bit itself the hook does nothing (`BIT_HOOK` is set): Bit core already puts `MEMORY.md` and `CLOUD.md` in the system prompt. The hook is for Claude Code.
- The key is lowercased, so `git@github.com:Org/Repo.git` and `https://github.com/org/repo` share one file, the same key Bit and Bit Cloud use.

## Testing

```bash
bash plugins/memory/tests/inject_test.sh
```
