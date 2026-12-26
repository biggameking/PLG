# scenes

<!-- DEVRULES:README-ANCHOR-START -->
## devrules Directory Map

- Path: `scenes`
- Anchor type: source-root
- Schema version: 2
- Default read depth: shallow

Use this compact map for ordinary navigation. Expand the project-owned `Project Context` section only when a change, failure, public-boundary question, risky side effect, or explicit capability-routing need makes deeper context relevant.

### Immediate Files

| Path | Signal |
| --- | --- |
| _none at this level_ | — |

### Immediate Child Areas

| Path | Signal |
| --- | --- |
| _none at this level_ | — |

Map coverage: 0/0 immediate source files; 0/0 immediate child areas. This is a navigation sample, not a complete symbol or dependency index. Enumerate the selected directory when the target is absent.

### Follow A Code Path

- Locate a named symbol with a bounded literal search in this area; read its definition and nearby imports. Use current source for signatures, not this map.
- For impact, search the exact symbol across repository source and separate definitions, imports, tests and actual calls. Follow aliases, re-exports and injected callbacks explicitly.
- At a language, IPC, route or event boundary, search the transport name on both sides; a text reference is a candidate edge, not a proven call.
- Return a compact chain of file:line evidence and the closest test. State unresolved edges and any excluded, ignored or truncated search scope. No matches never proves no callers.
- Route lookup, semantic references and dynamic calls through `devrules retrieve plan --repo . --intent <lookup|references|dynamic> --symbol <name> --json` when the method is unclear; follow `devrules/rules/context-fractal.md`. No index initialization or resident service is required.

### Escalation Rule

- Orientation or file lookup: stop after this map unless the code itself leaves the module boundary unclear.
- Implementation, debugging, external effects, or cross-module work: read the nearest applicable `Project Context`, then move to a parent or child anchor only when evidence requires it.
- README capability hints are discovery evidence only. Canonical devrules routing, authority, and completion gates remain authoritative.
<!-- DEVRULES:README-ANCHOR-END -->

<!-- DEVRULES:README-CONTEXT-START -->
## Project Context

This section is project-owned and preserved by devrules upgrades. Keep it compact. Ordinary file discovery should not require reading beyond the directory map above.

### Stable Responsibility

<!-- Add only stable module responsibility that is not obvious from file names. -->

### Public Boundary And Side Effects

<!-- Record public interfaces, dependency direction, persistent state, external calls, credentials, user data, or other non-obvious side effects. -->

### Capability Hooks

<!-- Reference exact devrules route, workflow, or Skill IDs only when they are genuinely applicable. Do not copy rule bodies or grant authority here. -->

### Area-Specific Checks

<!-- List the closest existing test, lint, build, or manual proof for this area. These are advisory discovery hints; execution still follows the routed workflow. -->
<!-- DEVRULES:README-CONTEXT-END -->
