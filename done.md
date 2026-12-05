Approved by review. MAR-80 is ready for you to look at: https://github.com/ahmed3mar/bit-plugins/pull/2

**What it adds:** a new `memory` plugin, made of Markdown and two shell scripts, with no Go program.
- **Where memory lives:** each project gets one `MEMORY.md` under `~/.bit/memory/`, outside the repo. The folder name comes from the repo's remote URL, or from its path when there is no remote.
- **`/remember <fact>`** adds one line to that file.
- **`/memory`** shows the file and offers to tidy it, asking before it rewrites anything.
- **The skill** says when a lesson is worth saving, and never to store tokens or passwords.
- **The hook** adds the file to the agent's context once per session, when the session starts or on the first prompt. It drops lines that look like secrets and adds at most 200 lines / 8 KB.

**What the reviewer checked:**
- `bit plugin validate plugins/memory` passes, and both hook events are accepted.
- `bash plugins/memory/tests/inject_test.sh` passes all 6 cases:
  - the hook's output JSON is valid;
  - the file is injected only once per session;
  - a 1 MB file is cut down to the cap;
  - lines that look like secrets are dropped;
  - two projects keep separate files, and a subfolder uses its repo's file.
- `bit plugin install ./plugins/memory -y` works, and `bit plugin list` shows `memory 0.0.1`.

**Not checked yet:** these need a person or a live run.
- `/remember tests need -race`, then a new thread in the desktop and the TUI, to see the agent knows it without being told.
- Loading the plugin in a real Bit Cloud task.
- The Settings → Plugins install.

GitHub would not record a formal approval, because the run's app identity opened the PR. The reviewer's verdict is a comment on the PR, so a person has to approve and merge it.
