## `codemap` plugin — two PRs, as planned

- **PR 1 (source):** https://github.com/marbit-io/agent/pull/19 — `plugins/codemap/` (`.claude-plugin/plugin.json`, `skills/codemap/SKILL.md`, `commands/codemap.md`, `README.md`), plus the catalog entry. No `.bit/plugin.json`, binaries, mods, panels, hooks or MCP.
- **PR 2 (bit-plugins):** https://github.com/ahmed3mar/bit-plugins/pull/1 — `release.sh` now handles a plugin with no `justfile`/`platforms` (skips build/tar/checksums and the `binaries` rewrite, still copies public files and records its tag); `release.yml`'s "Publish releases" step creates a release with no assets when `dist/<tag>` is empty; `plugins/codemap/` added directly plus the catalog entry and a README row, so it installs now without waiting on a release run.

SKILL.md is written in our own words (not Understand-Anything's or Floorplan's prompts): find-the-existing-artifact-first, a hard read budget (~25 files, first ~80 lines, grep over full reads), ≤40-node architecture diagram, a 4–8 step request-flow tour, an ERD page only when a schema exists, publish + share on a Bit Cloud worker.

### Tested
- `go test ./mod/plugin/...` — pass. Confirmed `plugin.Load("plugins/codemap")` finds the plugin and both its skill and command dirs (ad-hoc test, not committed).
- `bash -n release.sh` — pass.
- Dry run of `release.sh` against the agent checkout for `codemap`, with a stub `gh` that exits 1: produced `plugins/codemap` with no `binaries` key, `dist/tags` got `codemap-v0.0.1`, catalog kept every existing plugin + `codemap`. Ran the same for `db` (a program plugin): unchanged behaviour — still cross-builds/tars/checksums and gets its `binaries` URL. Dry-run tree discarded.

Didn't run the skill live on marbit-io/agent (no Artifact tool / UI in this environment) — nice-to-have per the plan, not blocking.

Setting status to in_review.
