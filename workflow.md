## How the memory plugin works

```
Thread A (any day)                          Thread B (later, same repo)
──────────────────                          ───────────────────────────
/remember tests need -race                  session starts / first prompt
        │                                           │
        ▼                                           ▼
memory-path.sh → project key                hooks.json → inject.sh
        │                                           │
        ▼                                           ▼
append "- tests need -race" ──────────►  ~/.bit/memory/<key>/MEMORY.md
                                                    │
                                                    ▼
                                   filter secrets · cap 200 lines / 8 KB
                                                    │
                                                    ▼
                                   additionalContext → the agent knows it
```

### 1. Which file belongs to a project
`scripts/memory-path.sh` turns the repo's `origin` remote into a key. For example, `git@github.com:ahmed3mar/bit-plugins.git` becomes `github.com-ahmed3mar-bit-plugins`, and the file is `~/.bit/memory/<key>/MEMORY.md`.
- A repo with no remote uses its top-level path as the key.
- Every subfolder of a repo maps to the same file. Different repos get different files.
- Clones of the same remote share one memory.
- The file never lives inside the repo, so it can't end up in a commit.

### 2. Saving a lesson
- **`/remember <fact>`** appends one line, `- <fact>`. It refuses anything that looks like a secret, skips exact duplicates and replies with the file's path.
- **The `memory` skill** tells the agent when to save a lesson on its own:
  - a fix that took several tries;
  - a project convention, such as how to run the tests;
  - a flaky command or a "don't touch X";
  - a correction from you.

  It also says what never to save: temporary task state, things already in AGENTS.md, and any secret.

### 3. Loading it in a new thread
`hooks/hooks.json` runs `scripts/inject.sh` on `SessionStart` and on `UserPromptSubmit`. The script:
1. Reads `session_id` and `cwd` from the hook input.
2. Checks for a marker at `~/.bit/memory/.sessions/<session_id>`. If it exists, the script stops, so the memory goes in **once per session**, not on every prompt. Markers are deleted after 7 days.
3. Finds the project's MEMORY.md. If there is none, it prints nothing.
4. Drops lines that look like secrets: `password=`, `token:`, `ghp_…`, `AKIA…`, `sk-…`, private keys and long hex or base64 strings.
5. Keeps at most **200 lines / 8 KB**. If anything was cut, it adds a note: `(memory truncated: run /memory to tidy)`.
6. Prints `{"hookSpecificOutput":{"additionalContext": …}}` with a short header that tells the agent these are notes, not orders that override you.

The script never blocks your prompt: any error means silent output and exit 0.

### 4. Keeping it short
**`/memory`** shows the file and offers to merge duplicates and remove stale lines, and it asks before it rewrites anything. **`/memory tidy`** does the tidy straight away.

### Turning it on
1. Run `bit plugin install memory@bit`, or install it from Settings → Plugins.
2. Enable it per project with `enabledPlugins`. It is off by default.

### Limits
- In a Bit Cloud task, the skill and commands load, but `~/.bit/memory` is lost when the worker ends. Syncing it is left as a follow-up.
- There is no database, background service or LLM call. It is all Markdown and two bash scripts that need `jq`.

PR: https://github.com/ahmed3mar/bit-plugins/pull/2
