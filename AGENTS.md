# PLG — Dev Rules


<!-- DEVRULES:ENTRY-START -->
## devrules Priority Context

If `devrules/always-readme.md` exists on this device, read it before applying the project-specific guidance below. When the device-local devrules instance is absent, continue with this repository's tracked guidance; do not fetch a private template or block ordinary open-source work. A device owner may initialize devrules separately.

When installed, devrules is the authoritative shared engineering context. This entry file is an Agent adapter and may add only repository- or tool-specific instructions. The managed block may be updated by `devrules/scripts/devrules.mjs`; preserve the surrounding official Agent entry content.

<!-- DEVRULES:ROUTING-START -->
## devrules Routing Card (generated)

Generated from `devrules/routing/root.json`; do not edit by hand.
Project projection: `game` (6/16 domains, mode=elastic; safety floor active; project-local routes preserved).
Runtime hooks route automatically. Without a hook receipt, open only the matched domain card below (skip unrelated manifests/flat hooks):
Select fitting leaves and record with `devrules routing query --repo <repo> --prompt "<task>" --select <leaf-id> --json`. If a card is absent in this checkout or the CLI is unavailable, use the matched domain's `manifest` from `devrules/routing/root.json`.
If a listed leaf card is absent in this checkout or the CLI is unavailable, use the matched domain's `manifest` from `devrules/routing/root.json`.

- core-engineering -> devrules/routing/cards/core-engineering.md: Engineering, diagnosis and Git safety.
- security -> devrules/routing/cards/security.md: Security reviews, threat modeling, bounded adversarial simula…
- long-horizon-coordination -> devrules/routing/cards/long-horizon-coordination.md: Cross-domain goal continuity, delegated project judgment, bou…
- product-design -> devrules/routing/cards/product-design.md: Product architecture, lifecycle, truth, user-facing surfaces…
- operations-release -> devrules/routing/cards/operations-release.md: Narrow destructive, financial, and device safety gates plus d…
- game-development -> devrules/routing/cards/game-development.md: Game production, Godot architecture, balance, playtests, save…

Always: for executable changes read `devrules/workflows/code-change.md` and use the closest sufficient proof; run `node devrules/scripts/code-health.mjs audit --repo .` only when the repository declares it as a gate or touched files show health pressure.
<!-- DEVRULES:ROUTING-END -->
<!-- DEVRULES:ENTRY-END -->

Godot 4.7.2, GDScript, headless-verified. Run the smoke suite before committing:

```
/Volumes/17333023680/Godot/Godot.app/Contents/MacOS/Godot --headless --path . -s tools/smoke_test.gd
# tail of output: "==== N checks, F failures, S skipped ====" must be 0 failures.

# offline probes (run when touching their lane):
#   tools/audit_data.py   — id cross-reference (species/items/recipes/tech): "ALL CLEAN"
#   tools/sim_balance.gd  — capture/raid/xp formulas: "SIM: 0 failures"
#   tools/sim_economy.gd  — every gold→transform→gold lane audited: "SIM-ECO: 0 failures"
#   tools/perf_probe.gd   — frame-budget gates incl. stress scenes: exits non-zero on budget breach
#   tools/leak_probe.gd   — node lifetime: ObjectDB leak census after load cycles
#   tools/package.sh [windows|web|android|all] — real exports into dist/ (build.txt ties to HEAD)
#   net_host.gd + net_join.gd — REAL two-process loopback session: run host
#     first (writes tools/net_host_state.txt), then join; verdict in net_join_out.txt
# One-off stage scripts live in tools/archive/ — not part of the gate.
```

Development is agent-assisted: Devin (Cognition's coding agent) drives the
audit / fix-round / scripted-playthrough sessions logged in ROADMAP.md and
commits under the `Generated with Devin` trailer — every gate in this file
binds it exactly as a human.

We are onboarding **Devin Bots** (Cognition's persistent teammates) on top of
that: an always-on bot is planned to own the recurring lanes — scheduled
`playthrough.gd` campaign rounds (the S124–S128 pattern: real crashes filed
back into ROADMAP.md as findings), periodic audit-NN sweeps against the
rules below with fix rounds, and gate keeping that runs the smoke suite +
lane probes before anything lands on main.

## Memory-safety contract (hard rules — the game must never crash or leak)

1. **Every runtime collection is bounded.** If a list accepts appends during
   play, it must expire entries (TTL/age), evict the oldest, or refuse at a
   `MAX_*` const in `src/game.gd`. Current caps: drops 400, projectiles 200,
   floaters 80, pals 220, box 400, egg parentage 32, merchant stock 64.
   New collections need a new `MAX_*` next to them — no exceptions.
2. **No parentless pals, ever.** Box pals live under `Game.box_holder`
   (process-disabled) via `box_pal(p)` / `unbox_pal(p)` — never `remove_child`
   a pal into the void. Any `Node` removed from the tree must be `free()`d or
   re-parented immediately; `queue_free()` only on nodes still inside the tree.
3. **Textures/images are cached, not rebuilt.** `_drop_tex`, `_light_tex`,
   `map_tex` follow create-once-reuse-forever. Never allocate `Image`/
   `ImageTexture` in `_process`/`_physics_process`.
4. **No per-frame allocations in hot paths.** Reuse scratch dicts/arrays or
   keep entries bounded; `duplicate()` for mutation-during-iteration is the
   established pattern.
5. **Untrusted input is coerced at the boundary.** Save data and net RPCs must
   pass type/shape/range checks before touching typed vars (see `load_game`).
   Bracket-access on foreign dicts is a crash — use `.get()`.
6. **AI cost scales with `pals.size()`** — `MAX_PALS` is also a CPU guard.
7. **New PNGs must be imported before headless runs.** After
   `tools/gen_assets.py` or the Blender kin pipeline creates a file, run
   `godot --headless --path . --import` once — `load()` silently returns null
   on unimported resources, and a null texture mid-`load_game` aborts the
   rebuild. Every `spr.texture` consumer guards with the chest.png fallback.
   Kin sprites are Blender-only: `tools/art/rig_auto.py` → `rigs_gen.py`
   (do not hand-edit), `blender -b -P tools/art/render_kin.py -- <sid>`,
   `python3 tools/art/post_kin.py <sid>`. `gen_assets.py` no longer writes
   `assets/kin/` unless `--kin-legacy` is passed. Far wild pals already
   tick at ~8Hz; keep new per-pal work behind the same accumulation pattern.
8. After changes: smoke test must report 0 failures, and the exit banner must
   not grow new `ObjectDB instances were leaked` counts vs. baseline
   (observed jitter is ~8-17 — treat >13 as a flag, re-run once).

## Rename & sweep rules (learned the hard way in S1)

1. **Mass renames live in ONE idempotent script** covering ids, display names,
   filenames, `.import` internals (source_file + dest_files), `.uid` files,
   `class_name`s, and docs. Never hand-patch a generated rename — fix the name
   table and re-run the whole pipeline including a final `--import`.
2. **Save migrations are written against the serialized schema** — enumerate
   every key `save_game()` writes before touching `Migrate`, not the runtime
   dict shapes they came from.
3. **Display-string replacements must be word-bounded and case-classed**
   (`PAL`/`Pal`/`pal`), and every remaining hit gets human review.
4. **Every rename ships a migration gate:** map values must resolve against
   current data (species/items/structures), plus a smoke fixture that feeds a
   legacy-shaped dict through `Migrate.save_dict`. `tools/check_ip.sh` is the
   committed "old lexicon is gone" check.
5. **Post-sweep orphan pass:** stale `.uid`, `.import` dest paths, export
   metadata, generator sources (`prototype/`, `tools/gen_*.py`) — a rename that
   the generators would revert on next run is not done.
6. New mechanics need checks that would fail on the old behavior, and checks
   must isolate their fixtures (see the `apex.raid = false` hardening — tests
   that depend on random world spawns or leaked raid state flake).

## Design invariants (hard rules — from the S2/S3 external reviews)

9. **Enumerate before you gate.** Before restricting a species/loot/spawn
   category, list every creation site first (`zone_pool`, `pick_wild_species`,
   `SPECIES.keys`, `BREED_COMBOS`, `gen_pal(`, `kin.gd").new`). Each site gets
   the filter or a written reason — put the list in the commit message.
10. **One canonical pool per invariant.** `acquirable()` / `acq_pool()` is the
    only "a species enters mortal pools" gate (no legends, no humans) — never
    per-site ad-hoc filters. The roster gate is `ownable()` (no humans) and
    the two catch chokes answer to `catchable()` (ownable + legends need
    `alpha` — only den heirs are ball-able). Intentional exceptions (dens,
    grotto, sigil raids) pick `LEGENDARY_DEN` deliberately and say so.
11. **Smoke checks assert invariants against DATA, not the implementation.**
    Never reuse the production predicate in its own test — tautological checks
    certify nothing (`spec.get("body")` vs `body_of()` was the S3 proof).
12. **Filter fields must exist.** Before `.get("field")` in a filter, confirm
    the key in the data; when two representations exist (inline `body` vs the
    `BODY` table) the filter must cover both — use the accessor.
13. **Shell input contract.** Every `_unhandled_input` consumer gates on
    `game.state` at entry, or the owner calls `set_input_as_handled()` —
    `return` alone does not own the event. New consumers get a smoke check
    that shell input can't reach gameplay.
14. **`reload_current_scene()` is not teardown.** MultiplayerAPI peers,
    AudioServer buses and InputMap survive it — `to_title` closes the peer
    first, and a client never `save_game()`s replica state into the solo file.
15. **`settings.cfg` is untrusted input** — coerce per key in `load_settings`
    (rule 5's boundary applies to every file we read, not just the savegame).
16. **Toggles own their transitions.** A switch that freezes a countdown
    defines what happens to armed state on re-enable (`raid_warned`/`theme`
    reset); pins share a const with the threshold they dodge (`RAID_WARN_T`).
17. **Tests leave no dirty state.** Anything written to `user://` in a smoke
    run gets backed up and restored (see the settings round-trip fixture).
18. **Ownable kin pass through one gate.** Every path that can put a kin in
    party/box/bench — catch, summon, load, shop, cage, boss-phase adds —
    answers to `ownable()`/`catchable()`. `resolve_sphere`/`net_catch` reject
    non-ownable targets regardless of `boss`, and legends additionally need
    `alpha` (den heirs only — phase adds/sigil spares stay immune); spawn
    pools filter at the source AND the catch layer refuses what slipped
    through. **The load gate is roster-scoped, not species-scoped** —
    `load_game` applies `ownable()` only to non-`wild` modes. Wild Iron Pact
    mobs legitimately live in `pals` and ride the save like any other world
    fauna; dropping them mid-list shifts every `party_idx`/`rparties` index
    after it (the S68 roster round-trip break).
19. **Pad binds may not collide with `ui_*` defaults.** `bind_gamepad` strips
    joypad events from every action it touches before adding its own — B can
    never dodge AND pause, and a scene reload can't stack duplicates.
20. **New kin fields are a save contract.** A gameplay-meaningful `Kin`
    member lands in `pals_data` write + load coercion + `pal_state_pack` (if
    net-visible), or carries a "transient by design" comment. Campaign tags
    (`spire_tag`, `phase`) get a save→load→kill smoke round-trip.
21. **Worldgen is seed-deterministic.** `regenerate()` reseeds the placement
    stream from `world.seed`; a joining client lands the same POIs/decor as
    the host. Delta-only sync assumes deterministic state — don't mix a
    session rng into placement.
22. **Fix the pattern, not the instance.** A gate added for one call site
    (`acquirable`, `net_id > 0`, `state` checks) gets grepped across every
    other site of the same verb before the fix is closed; replicas never run
    `hit()`/`kill_pal()` locally — authority lives at the choke point.
23. **Menu state resets on transitions.** `menu_sel`/`click_rects` belong to
    exactly one `state|panel`; a transition voids them before the next event
    dispatches. Cursors never wrap to a negative index.
24. **No dead predicates.** Match canonical ids (`ironpact_*`), never display
    or theme strings ("Iron Pact"). Every predicate added gets at least one
    smoke check that fires it positively.

## Required rules 25–126

The following sections continue this file. Read the relevant sections before editing, testing or reviewing. All original rules and gates remain mandatory. For a cross-cutting change, read every applicable section. If the scope is unclear, read all three.

- [25–60 · Load, teardown, and local input](docs/ops/runtime-guardrails.md) covers collections, identifiers, RPC checks, fixtures, world generation, events, transfers, UI, input and menus.
- [61–90 · Network state and ownership](docs/ops/network-guardrails.md) covers session identity, authority, rewards, snapshots, persistence, synchronization, throttles, ledgers and refused operations.
- [91–126 · Assets, simulation and verification](docs/ops/delivery-guardrails.md) covers packaging, platform differences, localization, data, identity, clocks, fixtures, progression, input, pacing, performance and verification.

Rules 25–126 include the S8–S12 multiplayer authority contract and its later additions. Follow numbered cross-references even when they fall in a different section. Run the smoke suite above before committing.
