---
name: codemap
description: Draw a clickable architecture diagram of a repo (or one of its folders) — modules, services, data stores and the main request flow. Use when asked to map a repo, explain where something lives, give an onboarding tour, or show the architecture of a codebase.
---

A codemap is a diagram artifact, not a document: it reuses the `Artifact` tool's diagram renderer (groups, nodes, edges, steps, pages) instead of writing prose. Keep the read cheap and the diagram small; the point is a map someone can click through in a minute, not a complete call graph.

## 1. Find the existing map first

Before reading anything, `Artifact` `list` and look for a title `Codemap: <repo>[/<area>]` (repo = the folder name at the workspace root; area = the `[area]` argument, if any). If one exists:
- `get` it to see its current groups/nodes/edges and `expected_version`.
- Update it in place — `publish` again with the same `artifact_id` and `expected_version`, or `edit` just the parts that changed.
- Never create a second artifact for the same repo/area; that defeats the point of a map that stays current.

If none exists, you'll `publish` a new one at the end.

## 2. Read cheaply, on a hard budget

You are mapping the shape of the repo, not understanding every line. Budget: **about 25 file reads, each capped at its first ~80 lines.** Skip vendored and generated code, `node_modules`, `dist`/`build`, lockfiles, and test files — none of them change the map.

Work top-down:
1. `git ls-files | head -200` or `LS` the root and its top-level and second-level folders, to see the module layout.
2. Read manifests where they exist: `go.mod`/`go.work`, `package.json`, `Cargo.toml`, `pyproject.toml`, `justfile`/`Makefile`, `docker-compose*.yml`, `Dockerfile`. They tell you the services, their build targets, and what they depend on (a DB driver, a queue client, an HTTP framework).
3. Read each top-level folder's `README.md` headings (not the body) for its one-line purpose.
4. Read entry points: `main.go`, `cmd/*/main.go`, `src/index.*`, `app/`, whatever the manifest points at as the binary/script.
5. `Grep` — don't read — for what wires modules together: imports between top-level packages, route registrations (`http.Handle`, `router.`, `@app.route`, `app.get(`), and clients for databases/queues/caches (`sql.Open`, `redis.`, `amqp.`, `kafka.`, an ORM's connection setup).

When the request names an `[area]` (a folder), scope every step above to that folder and its direct neighbors (what it calls, what calls it) — don't walk the whole repo.

## 3. Draw the diagram

Write the diagram JSON to `<scratch>/codemap-<repo>.diagram.json` (the artifact tool's scratch dir — ask for it, or use the one `Artifact` reports; never write it into the repo itself). Shape:

- `"type": "architecture"`, `"direction": "LR"`, a `"title"` of `Codemap: <repo>[/<area>]`.
- **Groups** = the top-level modules you found in step 2 (e.g. `core`, `cli`, `desktop`, `tui`, `cloud`, `plugins` for a repo shaped like that). Nest with `parent` only when a module has a meaningful sub-module worth its own box; don't nest for its own sake.
- **Nodes** = the binaries, services and packages that actually matter to the shape of the system, plus databases, caches, queues, object storage, external APIs, and the clients/users that start requests. Pick the closest `kind` (`service`, `db`, `queue`, `cache`, `user`, `external`, `client`, `storage`, `function`). Give each a short, plain-English `sub` (what it's for, not its package name again).
- **Edges** = the calls, imports or reads you found, each with a short label (a verb: "calls", "publishes", "reads"). Use `style: dashed` for anything async or event-driven (a queue publish, a webhook, a background job) and `solid` for direct/synchronous calls.
- **Cap: 40 nodes.** If a module has many small packages, merge them into one node for the module rather than drop the module's group entirely — a group with no nodes is a worse map than a group with one merged node.

## 4. Add a tour

Add 4–8 `steps` that walk the main request flow end to end (for an agent/CLI tool: something like user → CLI/desktop entry → core → model/provider → tools; for a web app: client → API → service → DB). Each step highlights the nodes/edges it touches and has a one-line caption in plain English. This is what makes the map clickable rather than just a picture.

## 5. ERD, only if there's a schema

Only when the repo actually owns a schema (SQL migration files, ORM model structs/classes, `schema.prisma`, or protobuf messages that map to stored rows), add a second page:
```json
{"pages": [{"name": "ERD", "type": "erd", "tables": [...]}]}
```
Cap at 12 tables, and list only the columns that matter (primary keys, foreign keys, the two or three fields that explain what the row is). Skip this step entirely when there's no schema — most repos don't need it.

## 6. Publish and summarize

`publish` the diagram with the title from step 1/3 — `artifact_id` + `expected_version` if you're updating an existing map, otherwise a fresh one. When this is running on a Bit Cloud worker (a `bit cloud task` context), also `share` the artifact and put the share link in your result, not just in the artifact.

Finish with a 3–5 line plain-English summary of where things live — enough that someone could navigate the repo from your words alone, before they even open the diagram.
