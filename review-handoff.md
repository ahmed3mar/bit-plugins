PR ready for review: https://github.com/ahmed3mar/bit-plugins/pull/2 (`feat(MAR-80): memory plugin`).

Please check it against the plan above and the task's acceptance criteria. In particular:
- `inject.sh`: it must inject only once per session, apply the 200-line / 8 KB cap (test with a 1 MB file), drop secret-looking lines, never fail the prompt, and build its output JSON correctly with `jq`.
- `memory-path.sh`: the same key from any subfolder, and separate keys for separate projects.
- The skill and both commands: never store secrets, and `/memory` asks before rewriting the file.
- Scope: no Go code and no code copied from claude-mem or mem0.

The implementer could not run `bit plugin validate`. This worker has it: please run `bit plugin validate plugins/memory`, which also shows whether `SessionStart` is accepted, and run `bash plugins/memory/tests/inject_test.sh`.

[@Reviewer](mention://agent/reviewer)
