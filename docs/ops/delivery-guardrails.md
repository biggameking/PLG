---
doc_id: PLG-DELIVERY-GUARDRAILS
doc_role: contract
status: Active
owner: engineering
updated: 2027-01-01
---

# Rules 91–126 · Assets, simulation and verification

These mandatory project rules continue [AGENTS.md](../../AGENTS.md). Original numbering applies across sections. Resolve references to project files from the repository root. Read the other sections for every area the change touches.

91. **Release artifacts are rebuilt, never updated.** `zip` refreshes
    members in place — files deleted between exports survive inside
    the shipped bundle. Delete the target archive first, and let the
    shell expand the file list so the member set is real.
92. **The PCK ships every .gd under the project — tools included.**
    `export_filter="all_resources"` compiles test fixtures and dev
    scripts into the release binary (legacy-ID strings and all).
    Presets must exclude `tools/*`; IP scanning then skips tools/ by
    design — so any fixture that DOES ship must live outside tools/.
93. **IP sweep scope covers every shipped surface, incl. CJK.**
    Locale files and store copy are user-facing bytes; a romanized
    community name (e.g. 帕鲁) is the same leak as an English id.
    check_ip.sh scans src/+locale/+store/ with CJK terms in the pattern.
94. **Platform-dead features are hidden, not shipped broken.** A
    button that cannot work on the target (quit on web, ENet co-op in
    a browser) gets gated at the surface — `OS.has_feature("web")` —
    and marketing copy carries the same platform qualifier.
95. **Batch-wrap edits verify parse per pattern, not per file.** The
    tr(str()) sweep failed twice on whole-file regex — winning
    approach was one explicit pattern per shape, parse-check after
    each. A silent no-match reads as success; grep for residue after
    every pass, and never let a wrapper regex span string literals.
96. **Translation keys are authored from call-site truth, not scrape.**
    ~91 zh.csv rows were dead because the keys were scraped from
    literals that never reached tr(). A key that no call site can
    produce is worse than a missing one — it lies about coverage.
    Verify keys against actual tr() args (incl. trailing spaces).
97. **Generated artifacts must be reproducible from committed source.**
    `rigs_gen.py` regenerates from `rig_auto.py` + `species_dump.json`;
    verify `python3 tools/art/rig_auto.py` produces no diff before
    calling a render batch done. A generator committed older than its
    output silently regresses the next regeneration.
98. **Data dumps must read the authoritative accessor, not the row.**
    `dump_species.gd` used `d.get("body")` while the truth lives in
    `SpeciesData.body_of()` — 15 species rendered the wrong archetype
    and mounts rendered unmountable. Any field with an accessor
    (`body_of`, `species_of`, `mountable`) is dumped via the accessor.
99. **Replacing an asset means retiring its old writer.** The
    procedural kin writer in `gen_assets.py` stayed live after the
    Blender pipeline shipped — one documented run would silently
    revert all sprites. Old generators get a flag gate (`--kin-legacy`)
    or are removed; never leave two writers targeting the same files.
100. **Verification is weakened never.** The crown-pixel check was
    loosened to pass the new sprites instead of restoring the
    accessory. When a pinned assertion fails after an asset swap,
    restore the feature the test described or move the pin to a real
    equivalent — do not widen it until anything passes.
101. **A declared provenance is a write contract.** A header that says
    "auto-generated from X — do not edit" makes X the merge target:
    the S71 skills landed in `skills.gd` + `gen_species.py` but not in
    `prototype/src/data/skills.ts`, so one regen would have reverted the
    feature while the header kept lying. Patch the .ts (and its type
    union) in the same commit, or retitle the header to hand-maintained.
    Cousin defect: a second copy of a table with zero consumers
    (`SPECIES_LIST`) drifts silently against the live one — dead tables
    get deleted, never updated.
102. **A widened bound needs its whole class swept — twice.** `party_cap()`
    replaced a literal 5 at eleven sites and the audit still found four
    guest lanes (`rebind_owner` slice, `r_send_out` stray-uid gate, guest
    catch auto-join, guest box-full guard) plus `MAX_BENCH`'s formula and
    the hotkey range. When a constant becomes a function, grep the literal
    in EVERY file that touches the concept — host paths first, then the
    remote/mirror twins, then the derived-const formulas, then the input
    and copy surfaces.
103. **A synced flag needs its disconnect+join story, not just its tick.**
    A value carried by env_sync also needs: state_snapshot (join-time,
    before any dependent strip), _on_server_disconnected (residue reset),
    and the mirror's HUD read site named. A flag synced only on the tick
    desyncs for up to a resend window at every join.
104. **Wire text carries the english key + raw args; the receiver tr()s.**
    Never tr() before an rpc — a zh host would broadcast Chinese to en
    clients. `note_remote(pid, key, args)` and `net_floater` translate at
    the receiving end; string args ride as data keys and get tr()d one by
    one (`tr_args`). New RPC text channels follow the same shape.
105. **locale/zh.csv is loaded at runtime** (`load_csv_translations`) —
    the headless csv_translation importer scans the file and silently
    produces nothing; a stale `.translation` binary hid an entire i18n
    batch behind a green suite. Do not commit `.translation` binaries or
    trust `--import` for locale work: edit the csv, run the suite.
106. **The csv is a format-template contract, linted in the suite.** Every
    row: 3 columns, unique msgid, en/zh placeholder-signature parity, and no
    lone `%` in zh when the key is `%`-formatted downstream (`50%` must be
    `50%%`). Reordering `%d` args across clauses silently swaps values —
    keep en arg order. `tools/` append scripts caused a fused row once:
    never `open('a')`-append without a trailing-newline guard — read, edit,
    rewrite the whole file.
107. **A rule written is a rule re-audited.** Rule 104 was in the file while
    `note_remote(pid, fmt % args)` and `note_remote(pid, k, [tr(name)])`
    shipped the exact violation it bans. When a protocol rule lands, grep
    every sender of that channel in the same pass.
108. **Runtime-read data files need `importer="keep"`.** `FileAccess` on a
    `res://` path with a real importer resolves through the remap — an
    exported build reads the imported binary or nothing. `zh.csv.import`
    is keep; verify with `--export-pack` + byte-probe the pck when adding
    another raw file read.
109. **Identity secrets never ride broadcast state.** `struct_sync` shipped
    `placed_tag`/`own_tag` to every guest while `hello()` treated tag
    possession as proof — a public handle became an auth credential and
    any peer could inherit a disconnected keeper's roster. Wire schemas
    carry only what receivers consume; anything `hello`/ownership checks
    trust must never leave the host. Adding a field to `*_wire_state`
    means asking "does a stranger need this?" not "might it be useful".
110. **Session identity binds first-write-wins.** `hello(pid, tag)` locks
    the pid→tag mapping for the session's life; a second differing tag is
    refused, an identical one is idempotent. Any claim-style verb that
    rewrites identity is a session-escalation hole.
111. **Echoes settle against the recorded hold, not the wire's number.**
    The optimistic-debit ledger (`pending_pays`) is the client's truth —
    a receipt may only bill up to `pay_hold(tag)`, and mirrored postings
    (`board_quest`) cap quantities and whitelist ids. A forged echo can
    then waste a packet, never mint goods.
112. **World-clock verbs need semantic gates, not rate limits.** A bucket
    slows abuse; a rule kills it — guest sleep requires `is_night()`, and
    one sleep rolls dawn so the gate self-limits. Prefer the domain
    predicate ("is it time for this?") before reaching for another bucket.
113. **Fixtures plant full rows or erase by dict, never both.** A fake
    `structures` row without `workers`/`node` crashed `net_remove_structure`
    mid-call — the aborted cleanup left residue that poisoned every later
    save/load pass (a 10-failure cascade from one bad fixture). Fake rows
    leave via `structures.erase`; real teardown wants real shapes. And
    snapshot EVERY ambient key a scan touches (`egg_parents` lives on any
    structure — clear all of them before asserting claims).
114. **Fixtures observe outcomes; they never simulate the code path.** My
    lumenite-shard test mirrored `int_range` + `next()` to predict a seed —
    a hidden consumer elsewhere in the call chain would silently shift the
    stream. The robust fixture re-arms the world (same cell, hp=10) and
    forces `rng.s`, then reads what actually spawned. Same family: a shared
    tick couples the variable under test to unrelated systems — my corpse-
    bag check died because `_process` runs walk-over pickup alongside
    decay; isolate by moving the player out of pickup radius, not by
    assuming the tick only decays.
115. **Text layout is measured in pixels, not character budgets.** The build
    bar's `.left(9)` truncations looked defensive until a screenshot showed
    ~160px of row text overprinting a 122px slot — char counts lie across
    fonts, locales (CJK glyphs are double-width), and composed strings.
    Fixed-pitch UI gets a `font.get_string_size` check at draw time (step
    the font down, crop as last resort) or pixel evidence on every layout
    change. Same audit: untranslated fragments hide inside format parts —
    `cost += id.left(4)` shipped raw item ids to zh players; wrap the
    composed unit, not just the headline string.
116. **Progression keys need a first-source audit, not just a use-site
    check.** `gauntlet_sigil` was only ever awarded inside its own reward
    loop — a perfect circular dependency that shipped a dead campaign arc.
    For every item/flag that gates progress, grep its WRITE sites and ask
    "can a player reach this without already having it?" — then add the
    check to the suite as a source-existence assertion. Corollary: worldgen
    collections that `load_game` can't repopulate via `place_pois` (POIs
    ride the save, not worldgen) must serialize AND self-heal — `spire_pos`
    merges validated `spos` rows then derives the rest from live guardian
    tags, so a pre-field save loses nothing.
117. **A serialization contract is verified writer→reader, not reader-only.**
    `spire_pos` serialized raw `Vector2i`s while the loader coerced
    `is Array` — every real save's markers were silently dropped, and the
    crafted-save fixture (which hand-wrote Array rows the writer never
    emits) still passed. When a collection crosses a boundary (save, wire,
    settings), the fixture must round-trip the REAL producer's output —
    a hostile-input coercion check plus a sentinel the derivation path
    can't fabricate. Same pattern bit twice this cycle: the E-stockpile
    gate enumerated "automated sites" by hand and missed six producers —
    match-arm lists that mirror a data property (`job.produces` /
    `st["store"]` writers) should be derived from the data or audited
    against the full writer set, not curated by memory.
118. **A curated roster must satisfy every gate it answers to.**
     `LEGENDARY_DEN` picked `nibhand`/`shadekin` for flavor (paladin,
     doom knight sprites) — both `body: "human"`, which `ownable()`
     rejected, silently capping `den_caught()` at 8/10 and making the
     Accord unearnable forever. When a hand-picked list feeds a
     progression gate (den heirs, quest targets, unlock rosters), the
     invariant is "every member can satisfy its purpose" — write the
     smoke check against the LIST (all members pass the eligibility
     predicate), not the predicate alone. Gates compose multiplicatively
     and no single-site review saw the whole chain.
119. **Input verbs ship on every device layer at once.** `inv` had a key
     and a touch verb but no pad path for a year of pad support — a
     pad-only keeper couldn't eat, heal, or equip. Every new gameplay
     action gets: keyboard binding + pad binding (`bind_gamepad` dpad/
     stick budget is documented) + touch verb or pause row, or a written
     exception — in the same change. The smoke check enumerates each
     verb's bindings per layer (`InputMap.action_get_events`), so an
     action added without a pad/touch route fails the suite, not a
     store review.

120. **A "dedupe scan" inside a per-element loop is a hidden O(n²).**
     `cell_of` looked like a 6-line helper; inside `tick_production`'s
     per-cell loop it was 1.3M compares/frame at cap. When the element
     already stores its key (`structures.*["pos"]` is the anchor), the
     scan is a lie — read the field, and grep EVERY call site of the
     helper before shipping (hud.gd had 4 more in draw paths).
121. **Skipped-needs containers must reset the skipped accumulator on
     exit.** Box kin don't run `tick_needs`, so `hunger=100` froze
     forever — every revive replayed the same KO 50s later. Any mode
     that suspends a decaying stat needs the transition-out to clamp it
     (or the suspension is a softlock dressed as mercy). And log the
     real cause — "KO'd" hid "starved" from the player entirely.
122. **Batch linear-in-dt ticks; cache stationary targets.** If a tick
     only does `x += dt * f(...)` work, an accumulator running it at
     4Hz is mathematically identical and drops every nested O(cells)
     helper to a quarter of the cost. AI that re-scans for a target
     which can't move (chests) should rescan on a clock, not per frame.

123. **Run the game and look at it.** Static reviews missed two defects
     that one screenshot caught in a second: text drawn past the screen
     edge, and the hint column a player reads every minute. A real
     playthrough harness (real verbs, real frames, PNG per beat) is a
     first-class audit — write one per visual domain, keep the shots.
124. **A memo needs an invalidation key, not just a TTL.** The heat
     cache was correct until a campfire appeared inside its 0.4s window.
     Cache keys must include the thing that can change the answer —
     and `size()` lies: a same-size raze+build swap nets zero. Use a
     monotone generation counter bumped at every mutation site
     (`_struct_gen`), and grep ALL write paths when wiring one —
     erase sites, footprint inserts, clears, and load rebuilds. TTL
     alone is a staleness bomb with a fuse.
125. **Owner-slice every ledger write; trace the reshape, not the
     pack.** Multiplayer credit that reads as "the world's record" must
     name whose book it lands in — the island's catalog (accord/dex)
     counts every catch, but a guest's kindex/missions need their OWN
     ledger riding home (`catch_credit` → `credit_catch_local`). And
     append-only wire fields only stay compatible if the reshape chain
     forwards them: `pal_state_pack[12]` becomes `spawn_net_pal[11]` —
     assert the field at the consumer's index, not the producer's.
126. **Mixed-outcome pays are audited best-of-branch, then summed.** A
     gacha/chest with a rare tier stays a mint if ANY branch's best exit
     (raw resale, processed resale, crafted value) beats its share of
     cost — killing the common branch leaves the rare one printing.
     Assert `Σ P(b) × max(exit_b) < cost` computed from live tables, so
     price edits re-validate instead of rotting. And a rate cap is a
     time gate, not a depth gate: if a sink is meant to absorb surplus,
     uncap the stock and let the conversion rate do the limiting.
