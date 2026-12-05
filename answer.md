**Both, but the automatic part depends on the agent noticing.**

- **Manual:** you run `/remember <fact>`. It always saves the line, unless the fact looks like a secret or is already in the file.
- **Automatic:** the `memory` skill tells the agent to save a lesson itself when one of these comes up:
  - a fix that took several tries;
  - a project convention, such as how to run the tests;
  - a flaky command;
  - a "don't touch X";
  - a correction from you.

  The agent decides and writes the line through `/remember`. Nothing forces it, so it can miss a lesson.

Nothing saves in the background: no hook reads the conversation and writes to memory. The hooks only *read* the file at the start of a session. Reading the transcript would need an LLM call in a hook, and the task ruled that out.

To make automatic saving more reliable without that, there are two options:
- A stronger line in the skill, such as "before you finish a task, check whether it taught you something worth remembering".
- A `Stop` hook that only *reminds* the agent to consider `/remember`. It would make no LLM call of its own.

Tell me if you want either one and I'll open a follow-up.
