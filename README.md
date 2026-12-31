# Bit plugins

The plugins of [Bit](https://github.com/ahmed3mar/bit), as a marketplace. This repository hosts each plugin's manifest, skills and programs for every platform; their source is maintained separately. Third-party plugins are only listed here, and installed from their own repository.

## Install

```bash
bit plugin marketplace add ahmed3mar/bit-plugins
bit plugin install db@bit
```

Or in the desktop app: Settings → Plugins → Browse. `bit plugin install` shows what a plugin runs on your machine before it installs, downloads its program for your platform from this repository's releases, and checks it against the release's `checksums.txt`.

`bit plugin update` installs newer versions; `bit plugin uninstall <name>` removes one.

## Plugins

| Plugin | What it does | Platforms |
| --- | --- | --- |
| `assistant` | A virtual you: answers on Telegram and Slack, keeps todos, opens other agents for work | macOS, Linux |
| `cc-safety-net` | Third party ([kenryu42/cc-safety-net](https://github.com/kenryu42/cc-safety-net)): blocks destructive commands and secret access before they run. Needs Node 22+ (without Node nothing is blocked); a repo can commit its own rules in `.cc-safety-net/`. Keeps a [local log](#cc-safety-net-local-log) of commands | All |
| `codemap` | Maps a repo as a clickable architecture diagram, with a tour of the main flow | All |
| `council` | Ask several models one question and compare their answers | All |
| `db` | MySQL, Postgres and SQLite: browse schemas and run queries, read-only by default | macOS, Linux |
| `github` | PRs waiting on your review, your PRs, the branch's PR and its checks | macOS, Linux |
| `impeccable` | Third party ([pbakaus/impeccable](https://github.com/pbakaus/impeccable), Apache-2.0): a design skill, 5 agents and UI checks after edits. Its hooks run a [native program](#impeccable-hooks) downloaded on first use | macOS, Linux |
| `memory` | Lessons per project that carry across threads | All |
| `routines` | Prompts that run on a schedule: briefings, checks, reminders | macOS, Linux |
| `security` | Network capture and security tools | macOS, Linux |
| `security-guidance` | Third party (Anthropic): warns on risky edits and reviews diffs for security with a model. Needs python3 | All |
| `simulator` | iOS Simulator and Android emulator: see, tap, type, install, launch, logs | macOS |
| `usage` | Tokens and API-price cost by day, project, model and thread, from local sessions | macOS, Linux |
| `worker` | This machine as a worker of a cloud org | macOS, Linux |

The catalog, [.claude-plugin/marketplace.json](.claude-plugin/marketplace.json), lists the plugins released so far.

## cc-safety-net local log

By default `cc-safety-net` logs the commands it allows and blocks, and details of sensitive-path denials, on your machine under `~/.cc-safety-net/logs/`, and keeps them for 30 days. It redacts secrets by pattern, so treat the logs as sensitive. Set `CC_SAFETY_NET_AUDIT_SCOPE=blocked` to leave out allowed commands; denials are still logged.

## impeccable hooks

`impeccable` is installed from [pbakaus/impeccable](https://github.com/pbakaus/impeccable) at a pinned commit, under Apache-2.0: see its [LICENSE](https://github.com/pbakaus/impeccable/blob/37401fe01e8af5734bf6d8707a59c08f4ee0f909/LICENSE) and [NOTICE.md](https://github.com/pbakaus/impeccable/blob/37401fe01e8af5734bf6d8707a59c08f4ee0f909/NOTICE.md).

It has three hooks, and each runs the plugin's launcher, which runs a native program (about 30 MB):

| Hook | When | Limit |
| --- | --- | --- |
| SessionStart | a thread starts | 5 s |
| PostToolUse (`Edit`, `Write`) | after an edit: checks the file and tells the model what it found | 5 s |
| Stop | a turn ends: a deeper check of the UI files edited | 30 s |

- **Which program runs.** The launcher takes the first of these:
  1. the file `IMPECCABLE_BIN` names, not checked;
  2. `bin/<os>-<arch>/impeccable` beside the launcher in the plugin, version check only;
  3. `~/.impeccable/bin/impeccable`, version check only;
  4. `~/.impeccable/bin/0.1.58/impeccable` (under `IMPECCABLE_HOME` if set), the copy it downloaded, checked against a SHA-256 listed in the plugin;
  5. an `impeccable` on `PATH` that answers as an Impeccable engine, of any version;
  6. otherwise it downloads 4 from the project's GitHub releases.

  So the SHA-256 covers only the downloaded program and its versioned copy (not re-hashed while its `.verified` stamp matches).
- **Network.** With the program there, the hooks use no network unless you've signed in to Impeccable. Then a thread's start asks `api.impeccable.style` which How we build lines are on for the repository, sending your token and a hash that identifies the repository.
- **Platforms.** Tested on Linux only; macOS is untested. Windows isn't supported for now: Bit runs hooks with `sh -c` and ignores the plugin's Windows command.
- **Reads and writes.** The hooks read the edited UI files, the stylesheets they use, and the project's design, config and build documents (`DESIGN.md`, `PRODUCT.md`, `.impeccable/` and the like). They write state in `~/.impeccable/` and the project's `.impeccable/`, and add the cache files to `.git/info/exclude`. A project's own `.impeccable/config.json` can turn on an audit log at any path you can write (`hook.auditLog`).
- **Offline.** A refused connection fails at once. On a network that hangs, until the program is there, a thread's start and each edit wait 5 s and each turn's end waits 30 s. To avoid that, fetch it beforehand with `sh ~/.bit/plugins/impeccable/skills/impeccable/scripts/impeccable engine-probe`, or uninstall the plugin.
- **The skill's own network use** is separate from the hooks': a daily update check, and a design catalog with anonymous telemetry that it asks about first. `IMPECCABLE_NO_UPDATE_CHECK=1` stops the check, `DO_NOT_TRACK=1` the telemetry, and `IMPECCABLE_OFFLINE=1` the skill's fetches, though not the program's download. Some commands, such as `live` and `generate`, use the network too: see upstream's [privacy page](https://impeccable.style/privacy).
- **Not yet in Bit.** The Stop check's findings don't reach the model, and edits made with `MultiEdit` or `ApplyPatch` aren't checked.

## Layout

```
.claude-plugin/marketplace.json     the catalog (Claude Code's format)
plugins/<name>/
  .claude-plugin/plugin.json        name, version, description
  .bit/plugin.json                  what Bit runs, and where its programs are
  skills/                           its skills, if any
```

Programs are release assets: `<name>-v<version>` holds `<program>_<os>_<arch>.tar.gz` for each platform, and `checksums.txt`.

## Releasing

Run the **Release plugins** workflow (Actions → Release plugins → Run workflow). It checks out the source at `ref`, builds every plugin whose version has no release yet (or those named), publishes the releases, then commits their public files and the catalog here. To release a plugin, raise its `version` in the source first.

The workflow needs, in the `production` environment:

- `SOURCE_REPO`: the private source repository, `owner/name`
- `SOURCE_TOKEN`: a token that can read it (Contents: read)
