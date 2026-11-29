# codemap

Maps a repo as a clickable architecture diagram — a skill and a command, no program.

- `/codemap [area]` draws (or updates) a diagram artifact: groups for the top-level modules, nodes for the services, data stores, queues and external APIs, edges for how they call each other, and a short tour of the main request flow. Give it a folder to scope the map to just that area.
- Rerunning it, on the whole repo or the same area, finds the existing `Codemap: <repo>[/<area>]` artifact and updates it in place rather than making a new one — the map stays one artifact per repo/area.
- It reads cheaply: manifests, top-level READMEs and entry points, grepped for imports and routes rather than read in full — about 25 files, their first ~80 lines, skipping vendored/generated code and tests. The diagram stays at or under 40 nodes.
- Works in the desktop app and the TUI, where the diagram opens beside the chat; on a Bit Cloud worker it also shares the artifact and includes the link in its result.
