# Project Truth

Compact project-local source of truth for **Kinbound (`PLG`)**. Not a transcript.

## Authority Boundary

- Current user instruction wins for intent; live repository, Godot runtime, and evidence files win for current state.

## Active Snapshot

- Current phase: First-session experience validation & post-campaign polish (Godot 4.7.2, `game-single/l`)
- Current outcome: Assisted campaign covers 5 towers, EX, 14 legendary offspring, pact, and ascension (70/70); Web export verified for new game, save, reload-continue, and full-viewport canvas fitting (`ea61efa`); PRD, storefront draft, and first-session study synced with evidence (`d928063`).
- Completion boundary: Core sandbox loop and campaign automation pass; real-human unassisted first session (5 players), normal-progression pacing, Windows & Android real-device checks, and co-op reconnect remain unverified.
- Next product step: Run 5-player unassisted first-session playtest per `docs/game/07_qa/first-session.md` and compare peaceful vs normal progression pacing.
- Product mode: Single-game Godot 4.7.2 creature-collection + camp-survival + tower-expedition sandbox (Windows primary, Web low-friction demo, Android debug export, optional host-IP co-op on native).
- Intended users: Single-player collectors/base-builders seeking meaningful companion role trade-offs ("who comes with you, who guards camp").
- Active non-goals: No settlement story arc, dedicated servers, Steam Deck certification, or new platforms in this wave; no unverified marketing claims ("every pal does every job / all 120 catchable / offline dispatch").
- Highest-priority gaps: Real-human first-session clarity (throw corridor, last-batch output visibility), normal-speed pacing & peaceful-mode XP balance, Windows/Android device verification, and formal Android signing/store readiness.
- Last reconciled: 2026-12-26

## Truth Ledger

<!-- DEVRULES:PROJECT-TRUTH-LEDGER-START -->
### PT-001 — Species & mount counts

- Kind: observed-fact
- Claim: 2026-12-26 project record · 120 species records include **108 party-eligible** (94 standard + 14 legendary lair paths); 48 meet land/flying mount body rules (actual mount requires status/saddle/distance). Source: `docs/game/00_governance/game-concept-brief.md`, `docs/evidence/baseline.md`.
- Authority: repository
- Verification: observed
- Scope: repository
- State: active
- Freshness: durable
- Source: docs/game/00_governance/game-concept-brief.md and docs/evidence/baseline.md
- Last confirmed: 2026-12-26
- Consequence: Recount from data and mount rules on changes.
- Relations: none

### PT-002 — Reconstructed PRD boundary

- Kind: observed-fact
- Claim: 2026-12-26 project record · Original PRD was absent on readable trunk; `docs/game/00_governance/game-concept-brief.md` (`Draft`) reconstructs scope from `ROADMAP.md`, `store/page.md`, and `docs/execution-plan/traceability-matrix.md`.
- Authority: repository
- Verification: observed
- Scope: repository
- State: active
- Freshness: durable
- Source: docs/game/00_governance/game-concept-brief.md
- Last confirmed: 2026-12-26
- Consequence: Keep the reconstructed brief in Draft until separately accepted.
- Relations: none

### PT-003 — Verified campaign vs untested human pacing

- Kind: observed-fact
- Claim: 2026-12-26 project record · Assisted campaign (70/70) and smoke checks (1068/0/1) pass; normal-player pacing, throw clarity, and unassisted 5-player first session are NOT yet verified. Source: `docs/evidence/optimization.md`, `docs/handoff/LATEST.md`.
- Authority: repository
- Verification: observed
- Scope: repository
- State: active
- Freshness: durable
- Source: docs/evidence/optimization.md and the handoff at d928063
- Last confirmed: 2026-12-26
- Consequence: Separate the assisted campaign from normal saves and unassisted sessions.
- Relations: none

### PT-004 — Platform & co-op scope

- Kind: observed-fact
- Claim: 2026-12-26 project record · Windows single-player is full-experience baseline; Web (`ea61efa`) verified for canvas fitting & save/reload; Web does NOT promise native co-op; Android formal signing/store release remain unverified.
- Authority: repository
- Verification: observed
- Scope: repository
- State: active
- Freshness: durable
- Source: ea61efa and docs/handoff/LATEST.md at d928063
- Last confirmed: 2026-12-26
- Consequence: No store readiness, device or co-op acceptance follows from Web testing.
- Relations: none

### PT-005 — Godot docs isolation

- Kind: observed-fact
- Claim: 2026-12-26 project record · `docs/.gdignore` keeps all Markdown documentation out of Godot resource imports. Uncommitted local art/scene work (`scenes/README.md`, `style_slice/`) must remain preserved and excluded from doc commits.
- Authority: repository
- Verification: observed
- Scope: repository
- State: active
- Freshness: durable
- Source: docs/.gdignore and the 2026-12-26 project record
- Last confirmed: 2026-12-26
- Consequence: Check actual local changes anew. Keep other contributors’ assets separate.
- Relations: none
<!-- DEVRULES:PROJECT-TRUTH-LEDGER-END -->

## Historical Candidate Inbox

<!-- DEVRULES:PROJECT-TRUTH-CANDIDATES-START -->
- Status: no-project-evidence
- Last private index: 2026-12-06T05:42:05.135Z
- Matched sessions: 0
- Stored candidates: 0
<!-- DEVRULES:PROJECT-TRUTH-CANDIDATES-END -->

## Maintenance Notes

Keep L0+L3 cold-start total <= 24 KB. Supporting records live in `decisions.md`, `lessons.md`, and `project-profile.md`.
