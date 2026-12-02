---
name: memory
description: Keep lasting lessons about this project so later threads don't repeat the same mistakes or re-ask the same questions. Use when a fix took several tries, a project convention or a flaky command comes up, the user says "don't touch X" or corrects you, or when asked to save/show/tidy project memory.
---

Each project has one small file, `~/.bit/memory/<project key>/MEMORY.md` (its path: run `scripts/memory-path.sh`, resolved by the plugin's commands and hook the same way). It is read into the start of every new thread of this project, so what you put there is what the *next* you knows without being told again.

## When to save a lesson

Save it with `/remember <fact>` when it is something that will still be true next week and would save real time to know up front:

- A fix that took several tries (the root cause, not the back-and-forth): "the flaky test needs `-race` disabled locally", "migrations fail unless `make db-reset` runs first".
- A project convention: how to run the tests or the build, the branch-naming scheme, which linter config is authoritative.
- A flaky or slow command, and the workaround: "`npm ci` hangs behind this proxy, use `npm install --offline` instead".
- "Don't touch X": a file, a generated artifact, a migration already shipped, a dependency pinned for a reason.
- A correction the user gave you that you'd otherwise repeat: a wrong assumption about the stack, a naming mistake, a tool they don't want used.

## When *not* to save

- Anything temporary or true only for this session (a port number you're using right now, today's error message).
- Task-specific state (what you're currently implementing, a TODO for this PR) — that belongs in the task or the plan, not here.
- Anything already written down in `AGENTS.md`, the README, or other project docs. Memory is for what isn't written anywhere else.
- Anything you're not sure is actually true — a guess doesn't belong in a file that later threads will trust.

## Format

One fact per line, as `- <fact>`, plain and short — the same shape and limit as the assistant plugin's `MEMORY.md`: lasting facts only, roughly 200 lines at most. There is no second format and no sections beyond that: just a flat, append-only list a human could skim in a minute.

When the file is getting long or has drifted (duplicates, stale facts, fixes that no longer apply), tidy it instead of letting it grow forever: merge near-duplicate lines, drop what's no longer true, keep the most useful ~200. `/memory tidy` does this; always show the diff and ask before rewriting, unless the user already said to tidy.

## Secrets — never store these

Never write a token, password, API key, private key, connection string with credentials, or any personal data into memory. If a lesson would require naming one, describe the lesson without it ("the staging DB needs the `STAGING_DB_URL` env var set" — not the value). The `/remember` command refuses lines that look like secrets, and the injection hook drops any that slip through, but the real guard is: don't write them in the first place.

## Where it lives

`scripts/memory-path.sh [dir]` prints the file's path for a directory (default: the current one) — the same script the `/remember` and `/memory` commands and the injection hook all call, so they never disagree. The file lives outside any repo, under the user's home folder; nothing in it is ever committed, pushed, or visible in the project's git history.
