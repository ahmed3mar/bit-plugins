---
name: council
description: Ask several models the same question in parallel and compare their answers. Offer it (never run it unprompted, it costs one run per model) for high-stakes calls: an architecture choice, a debugging dead end, a security question, or before a risky change. Run it on /council.
---

A council is a second and third opinion from different models, using the providers Bit already has. No keys, no server. Each seat is a read-only subagent; you then compare.

## Default seats

Default seats: (none set, pick automatically)

To pin your own, replace the line above with up to three `provider/model` ids, e.g. `Default seats: anthropic/claude-opus-4, openai/gpt-5, google/gemini-2.5-pro`. They are used when `--models` isn't given.

## When to offer one

Suggest `/council` when the user faces a hard, costly-to-reverse decision: architecture or design choices, a bug they are stuck on, a security question, or a risky change (in a cloud task too). Say it costs one run per model and let them decide. Skip it for simple or easily undone questions.

## 1. Parse the arguments

Input is an optional `--models a,b,c` (comma-separated `provider/model` ids) followed by the question. With no question, ask for one and stop.

## 2. Pick the seats

Run `bit models` to list the configured `provider/model` ids.
- **`--models` given**: check each id against that list. Report each unknown one by name and carry on with the rest. If none is left, stop and say why.
- **Otherwise**: use the "Default seats" line if it names models; else pick up to 3, each from a different provider when possible, taking each provider's strongest general model.
- **Only one model available**: say so, ask that one model only (one seat, no comparison, so skip the synthesis), and note that a second provider would give a real council.

## 3. Say the cost, build one brief

Before starting, say: "Asking N models: a, b, c". Then write one compact brief: the question plus only the files, paths or short excerpts it needs. Never paste the whole thread.

## 4. Run the seats in parallel

Make one `Agent` call per seat, all in the same message, with `subagent_type: "Explore"` (read-only) and `model` set to the seat. Give every seat the same prompt: the brief and the question, then "Read-only: you may read and grep the repo, but never edit files or run commands that write. Answer in at most 300 words: recommendation, reasoning, risks, confidence."

**Fallback trap**: if a model can't be resolved, the child runs on the caller's model and its result starts with `Model "<x>" isn't available (...); the agent runs on <y>`. When you see that, report the seat as unavailable and do not present it as a separate opinion (and don't count it in the synthesis).

## 5. Show the result

1. **Synthesis**: where the seats agree, where they differ (say which seat held which view), and your recommendation.
2. **Each answer in full**, under its model name, one fold away:

```
<details><summary>provider/model</summary>

answer

</details>
```

Plain Markdown only, so it reads the same in the desktop, the TUI and a Bit Cloud worker. List unknown or unavailable seats at the end.
