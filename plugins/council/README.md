# council

Ask several models the same question and compare their answers — a skill and a command, no program, no keys.

- `/council [--models a,b,c] <question>` starts one read-only subagent per model, in parallel, with the same brief. You get a short synthesis (where they agree, where they differ, a recommendation), and each model's full answer one fold away under its name.
- It uses the providers you already set up in Bit. Without `--models` it picks up to three, each from a different provider when it can. An unknown model in `--models` is reported and skipped; with only one model set up it asks that one and says so.
- It says how many models it will ask before starting, since each seat costs a run, and keeps the context to what the question needs.
- Default seats: Bit has no settings store for markdown plugins, so edit the `Default seats:` line in `skills/council/SKILL.md`.
- Plain Markdown output, the same in the desktop, the TUI and a Bit Cloud worker.
