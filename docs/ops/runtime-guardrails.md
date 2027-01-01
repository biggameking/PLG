---
doc_id: PLG-RUNTIME-GUARDRAILS
doc_role: contract
status: Active
owner: engineering
updated: 2027-01-01
---

# Rules 25–60 · Load, teardown, and local input

These mandatory project rules continue [AGENTS.md](../../AGENTS.md). Original numbering applies across sections. Resolve references to project files from the repository root. Read the other sections for every area the change touches.

## Multiplayer authority contract (from the S8–S12 audit)

25. **Every load/teardown clears every runtime collection, or names the
    exception in a checklist at the function head** (`pals`, `box`, `bench`,
    `party`, `remote_parties`, `drops`, `net_drops`, `drops_wanted`,
    `spheres_flying`, `projectiles`, `structures`, `boss_respawns`,
    `spires_done`, `crowned`, `lure`, `treasure`, `focus_target`, merchant,
    `gauntlet`, `hint_seen`, `explored`). A new collection adds its reset at
    `load_game` AND `regenerate` in the same PR — `bench` proved the
    checklist matters.
26. **Proximity-gated RPCs fail closed.** `ghosts.get(pid)` returning null
    refuses the op (`gp == null or dist > R`), never skips the check — one
    helper shape, applied at every request handler (`take_drop`,
    `net_harvest`, `net_place`, `net_demolish`, `assign_req`, `pal_hit`).
27. **Client-claimed values are untrusted input.** Handlers re-derive or
    bound anything the client asserts (behind flags, item ownership, tech
    unlocks, hit damage, positions). `cap_lv`'s clamp is the shape — extend
    the shape.
28. **A probe/sim gate must call production code or it gates nothing.**
    Un-callable formulas get extracted to a shared static
    (`Combat.raid_day_bonus(day)`) used by both sides. A gate over a local
    copy is a tautology; "keep in lockstep" comments don't count.
29. **Kill/box/destroy paths scrub every roster the uid can appear in** —
    `party`, every `remote_parties` row, `bench`, `pals`,
    `job_site.workers`. Before closing, grep `\.erase\(.*uid` across every
    verb of the same class.
30. **Tests leave no dirty state — all of `user://`, not just settings.cfg.**
    `savegame.plg` gets backup/restore too; no real sockets left bound
    (loopback-free stub or close post-check); a finally-position cleanup runs
    even on mid-run abort.
31. **Serialized/whitelisted string ids carry the full three-part check** —
    `begins_with(prefix)` + `is_valid_int` + `0 <= int(rest) < size` —
    copied whole to every site (save loader, wire validator, predicate
    reader). `int()` accepts garbage→0 and negatives. One validator
    (`spire_tag_ok`) for all readers.
32. **tr() slices ship a coverage inventory.** A locale PR lists every
    user-visible emit site (`log_msg`, `floater`, `draw_string` literal,
    `menu_row` label, data strings) and wraps it or records the exclusion in
    the CSV header/docs. A CSV key with no producing `tr()` call is dead —
    grep `tr("` vs keys as the lint. CSV fields containing commas must be
    quoted — `\,` escapes are literal, not escapes.
33. **Deterministic worldgen produces each synced entity through exactly one
    channel on clients.** If a replica system carries it (drops→`net_drops`,
    structures→`struct_sync`, kin→`pal_sync`), the client's `regenerate` must
    not also spawn a local copy — or name the deliberate exception like
    `tick_migration` did, in the commit.
34. **Every wiring check ships its negative.** Slam outside phase 2, catch
    on boss/legend, box op on a non-owned uid, harvest with no ghost, strike
    during a panel, load with non-empty bench — the positive assertion
    without its gate-check certifies half the contract.
35. **A gate class has layers — grep them all.** Gating frame-loop ticks but
    not interaction verbs, or gating verbs but not key bindings, ships the
    same hole twice. Closing a class means enumerating its LAYERS: per-frame
    ticks, E-verb/item-cost interactions, save/load verbs, net-control keys,
    and RPC handlers. `client_locked()` is the interaction-layer gate; key
    handlers refuse mid-session (`host_net`/`join_net`/`load_save`); save
    verbs refuse on client AND on host-with-guests.
36. **A "named exception" needs its consequences reconciled, not just a
    comment.** `tick_migration` was documented as the local-fauna exception
    while its downstream effects (real AI, real loot, roster capacity,
    catchability, uid-space collision) were never owned. If an exception
    survives review, enumerate every consumer of the thing it produces.
37. **Event flags must be released at capture.** `raid`/`raid_t0`/`gauntlet`
    mark a *temporary invader*. Every catch/convert path must demobilize
    (see `release_event_flags`): a caught raider that keeps its flag re-arms
    `danger_active`, blocks sleep forever, and strands the gauntlet counter.
38. **Validate untrusted input at the source, not at each consumer.**
    `sync_pos` wrote the one coordinate every proximity gate trusted — the
    gates were "fail closed" against a fully spoofable value. Sanitize the
    write once (finite/bounds/step-cap) and downstream checks become honest.
39. **Sentinel migrations are a grep-able defect class.** `aggro = 0` meant
    "the host keeper" at ~12 sites; migrating only the proximity scan left
    every provoke-path (hit, catch-fail, herd-pull, raid fallback) aiming
    guest aggression at the host. When a sentinel gains a second meaning,
    sweep every literal site of the old one in the same change.
40. **Symmetric damage paths share one state rule.** Melee was paused-
    immune while projectiles weren't. If two hit paths disagree about a
    gate (`state`, dodge, god-mode), they share one predicate or the
    difference is a documented asymmetry.
41. **Shape the allowance, don't drop the cap.** A 12-tile step cap on
    `sync_pos` killed legit teleports too (waypoint hops, death respawn).
    The fix is a destination-shape rule — big jumps may only land on
    sanctioned travel nodes, and outbound-only nodes require a node
    departure — never "trust the client when it says teleport". Claim
    clamps get the same treatment: bound `pal_hit` claims at ~3x the
    honest formula ceiling (500), not "whatever fits in a float".
42. **Test fixtures must not depend on world state a later load can
    erase.** The save-coercion tests reload with `structures: {}`, so a
    blink test that hunted "an existing waypoint" found nothing. Plant
    the structures the test needs (or compute provably-empty spots) —
    a check that reads ambient world content flakes on suite order.
43. **Bound untrusted claims against the model, not a magic number.** A
    flat 500 clamp on `pal_hit` still let a client deal ~10x real damage.
    The honest bound is the formula's own ceiling: run Combat.damage at
    max plausible atk vs the actual target's def, add small slack, cap
    there. Claims you can't re-derive get model bounds, not wishes.
44. **Ring-buffered signals need content asserts, not size deltas.**
    `messages` (6) and `floaters` (80) evict at cap — `size() - before`
    is 0 even when a call fires. Assert on the tail's content instead.
    Bucket-gated RPCs in tests: `_throttle` lives on the ghost's meta —
    set_meta a fresh token between sequential probes or the second call
    starves at the rate gate, not the logic gate.
45. **Ghost-gated handlers fail closed when the ghost is missing.**
    Every sender-proximity/sender-bucket check resolves through
    `ghosts.get(pid)` — a null ghost means refuse, and headless tests
    must `spawn_ghost(sender_pid)` before calling the RPC, not just
    set `is_host`.
46. **Transfer paths normalize every per-kin flag, not just `mode`.**
    `orphan_guest_kin` boxed expedition pals still `visible=false` with
    cargo attached — every sibling box path clears `carry`/`job_site`.
    When a kin changes containers, scrub the full flag list
    (`visible`, `carry`, `job_site`, `owner_*`) or it resurfaces as an
    invisible worker / stasis cargo / rebindable wild.
47. **Clamp bounds derive from the model's real max — verify the number.**
    `cap_lv` was "fixed" to 20 while the reachable range is 1..6
    (`capture_level = 1 + statue≤5`). When a bound is meant to match
    honest play, compute it from the data (perk caps, item tables,
    level max) — a plausible-looking constant IS the exploit.
48. **Session-surviving identity is the tag, not the pid.** Structures
    stamped `placed_by = pid` kept raze rights only until the peer
    rejoined with a new id — the persistence was hollow. Anything that
    must outlive the connection (roster, build ownership) keys on
    `peer_tags[pid]`; pids are for live-session checks only.
49. **Test the routing layer, not the callee.** `m_join` lived in
    `shell_act` but was never registered in `SHELL_ACTS` — the click
    path was dead while `hudn.shell_act("m_join")` stayed green. Verb
    tests must drive `run_click` / `_unhandled_input`, and any new
    shell act needs its registry entry in the same edit.
50. **A new input verb is three contracts: flag, resource, effect.**
    Touch sprint set `touch_sprint` and billed 12 SP/s while the speed
    term never read it — pure stamina tax at 1.0×. When a verb drains
    a resource, assert the payoff it buys, not just the flag and the
    cost.
51. **Transition handlers must live in every transition site.**
    `_unhandled_input` released the joystick on menu swaps, but
    `_process` performs the same `_menu_key` sync one frame earlier —
    the release never ran and mid-drift pauses latched a phantom run.
    Any state/panel transition cleanup belongs in a shared helper
    (`_release_stick`) called from BOTH sites.
52. **Sibling mutation paths must share the recall tail.** Three structure
    removers existed — `demolish_at`, `raze_structure`, `net_remove_structure`
    — and only the local one forgot `exp_pal` recall, stranding expedition
    pals invisible forever. When a new removal/mutation path is added, grep
    the sibling list and mirror the FULL tail (workers, exp_pal, store,
    chest_ref, anchors) — or extract it.
53. **Zone gates and their consumers share ONE radius table.** `touch_zone_hit`
    used JOY_R+8/BTN+8 while `touch_down` claimed at JOY_R*1.7/raw-BTN — taps
    in the gap either double-fired or went dead both directions. Any paired
    hit-test (gate + handler, bounds check + consumer) derives from one
    helper (`joy_grab_r`/`btn_r`), never two literals.
54. **Strings that cross a boundary get tr() at the call site.** `log_msg`
    stores raw text — two zh.csv rows sat dead because callers passed
    literals. Every log/note/message string that reaches a user goes through
    tr() where it's emitted, with a zh row in the same commit.
55. **Every modal needs a same-class exit.** Touch gates hid the whole verb
    cluster when `game.panel != ""` — including the only way to close it.
    Panels became one-way doors on a slab (Inv opened, Esc-less devices
    could never leave). Any input-mode gate that swaps the control set must
    keep a visible escape affordance in the NEW set (☰→✕ here), and smoke
    must exercise "open then close" through the real event path.
56. **Menu rows are a bounded collection too.** Pause rows grew past the
    648px floor: 11 rows × 40px can't stack under a title. Row collections
    that vary by state need a fit rule — the pause shell falls back to two
    columns over 7 rows. New rows must be counted against the worst-case
    viewport, not the dev screen.
57. **A list that can outgrow its panel must scroll.** Six panels clipped
    at the floor (chest/craft/shop/inv/kinbox/statues) and the tech tree
    silently amputated 34 of 70 unlocks — dead content on EVERY input
    class. Any list drawn from an unbounded collection gets a per-panel
    `*_scroll` offset, `_panel_scroll` wheel arm, and `_scroll_btns` tap
    arrows when it overflows — drawn via display index (`di = i - scroll`),
    never by mutating the source index.
58. **draw_* receives viewport SIZE, not a panel rect.** `draw_statues`
    painted every row off-screen for its entire existence (perks/infusion
    were a dead system) because it treated `r` as a Rect2. First statement
    of every panel draw is `var rr := Rect2(...)` built from the size —
    and a smoke check or eyeball must prove rows land inside it.
59. **A feature's input gate must cover every state that can reach it.**
    Pause-shell rows opened chat/join/guide, but their key handlers sat
    below the shell's eat-everything return — typing worked only in
    "play". When a panel gains a new entry point, audit its handlers
    against every state that can reach it and hoist the handler above
    the earliest consumer it must outrank.
60. **Handled clicks are a contract, not a courtesy.** Any event a panel
    consumes must call `set_input_as_handled()` — otherwise the same
    press falls through to melee/throw/ghost-placement below. Assert the
    flag in smoke, not just the side effect.
