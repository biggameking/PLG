---
doc_id: PLG-NETWORK-GUARDRAILS
doc_role: contract
status: Active
owner: engineering
updated: 2027-01-01
---

# Rules 61–90 · Network state and ownership

These mandatory project rules continue [AGENTS.md](../../AGENTS.md). Original numbering applies across sections. Resolve references to project files from the repository root. Read the other sections for every area the change touches.

61. **Presence is not liveness.** `multiplayer_peer != null` stays true
    on a dropped socket — gate UI on a `net_live()`-style check that
    reads `get_connection_status()`, never on pointer presence.
62. **A sync field absent on the wire is not an empty value.** `struct_sync`
    refreshed `cur["store"] = e[3] if present else {}` — every pack built
    without the field wiped every mirrored chest (11 lair chests emptied
    mid-suite). When a wire payload can carry a field optionally, gate the
    write on presence (`e.size() > 3`), never on a defaulted read.
63. **Guard the irreplaceable, not the category.** First draft refused ALL
    kinbox razes — but the outpost network is designed to promote a backup.
    The audit's harm case was losing the LAST anchor, so the guard is
    `pos == kinbox_pos and extra_boxes.is_empty()`. Before gating a whole
    type, find the code path that makes a member legitimately removable —
    demolish_at's own promotion tail was the spec.
64. **Sibling verbs pay one price, not just share one predicate.**
    `can_dodge()` was already shared, but the cost triple (0.35s / -15 SP /
    0.8s wait) lived in both the key path and the touch verb — three magic
    numbers to drift. Extract the verb (`dodge()`) too; a shared predicate
    with duplicated effects is half a contract.
65. **`get_peers()` needs a live peer, not just a pointer.** Calling it
    while `multiplayer_peer == null` emits an engine ERROR — every
    `give_remote`/`note_remote` on an offline rig or test harness was
    dirtying output. Guard the peer handle before asking for the list.
66. **Deterministic assertions need a drained world, not just parked
    actors.** The tranq test parked the herd but left stray projectiles in
    flight — every `fire_player_shot` departs from `player.pos` and one
    stray hit erases `sleep` per kin.gd's any-hit-wakes rule. Drain
    transient collections (projectiles/drops/floaters) before
    timing-sensitive checks; `projectiles.clear()` before the shot is the
    contract, same as the clears at steps elsewhere.
67. **A remote verb ports its gate before its effect.** `condense_remote`
    shipped owner-filtered logic but no `kin_condenser` reach — the remote
    twin was a strict superset of the local exploit surface. When wiring a
    guest verb, port the local's precondition (structure, range, stock,
    merchant) first, then its effect; a request that skips the gate IS the
    exploit.
68. **Pay the actor, not the local.** `kill_pal`'s loot/xp/hunt-credit
    defaulted to the host's bag because pid threading stopped one hop
    short (`hit` carried `provoked_pid`, `kill_pal` never saw it). Any
    shared verb that mints rewards routes them by actor pid at the
    mutation point — `give_remote`/`xp_gain` — never to whichever bag is
    local on the authority.
69. **A wire pack the harness never calls is already broken.**
    `state_snapshot`/`pal_state_pack` shipped `p.lv` for a property named
    `p.level` — every real join and every 2Hz broadcast would have died,
    invisible until the suite invoked them directly. Any new pack/snapshot
    function gets a harness call in the same commit; seed ≥1 live entry so
    `all()`/`any()` can't pass vacuously on an empty roster.
70. **A mirror writes to its own slot only.** Client replicas must never
    overwrite a live authority entity — `net_merchant_apply` is called
    solely from host-guarded handlers, and the smoke drill steps the real
    merchant aside before applying. If a helper can clobber host truth
    when invoked off-lane, gate it or quarantine it in the test.
71. **No honest path to a free mutation.** Goods minted host-side before
    payment lands are a mint exploit the moment ANY resale route exists
    (`bought` subtracted from an empty stack and the goods stayed —
    buy→sell printed gold). The honest client's UI must gate on
    affordability BEFORE the request flies (`board_done`/`buy`/`infuse`
    pattern); the echo then pays best-effort. Forged clients remain the
    documented bound — the gate is for honest hands.
72. **Ownership rides the claim, not the live pid.** `egg_parents` and
    `egg_inc` entries carry their owners' ids/tag because a stored pid
    rots the moment its session ends — resolve a dead pid to
    orphan-plus-tag (hello rebinds), never to a ghost owner that locks
    the kin out of every roster. Same for `placed_tag` on structures:
    tags outlive pids.
73. **Shared caps are per-owner slices.** A cap that protects balance
    (`max_base_pals`) must count the actor's own slice
    (`base_pals_of(pid)`), not the shared pool — otherwise a guest's pile
    silently starves the keeper's workforce with no eviction path.

74. **Explicit null clears; absence means "no change".** Every mirrored
    state field is tristate — a freed captive (`cap: null`) or an emptied
    crew (`wk: []`) can never ride "key missing", or the replica keeps a
    ghost value forever. `struct_wire_state` always ships `wk`/`timer` even
    at zero; apply-side `has()` + `erase()` pairs carry the distinction.
75. **A relay checks the wire, not the flag.** `rpc()` inside a request
    handler runs against the real peer — `is_host` true with a CONNECTING
    peer (or a torn-down one) spams "RPC via a peer which is not connected".
    Guards that precede an `rpc()` call check
    `get_connection_status() == CONNECTION_CONNECTED`, not just non-null.
76. **The host's own packets are truth, not suspect.** Position policing
    (`sync_pos` first-fix/step cap) is a host-side verb on guest claims —
    a client never runs it for another guest (the `peer_pos` relay is its
    only truth), and the host's own avatar (pid 1) can't spoof itself.
    Applying the gate to authority packets strands the host invisible
    past spawn+12.
77. **Same-shape fixes must enumerate every site.** Determinism lanes, reach
    gates, mirrors, pay-first — when a pattern lands on one site, list its
    siblings first. The phantom-wall class resurfaced a third time because
    the earlier sweep patched `regenerate` and left `_ready` on the same bug.
    Sweep sibling sites at write time; don't defer discovery to the audit.
78. **Cost verbs pay first; every refusal refunds.** Effects are host truth,
    the bag is client truth — effect-before-echo turns a dropped wire into a
    mint. New spend verbs default to `pay → req → done/rej`; an echo settles
    the ledger, it never debits.
79. **Snapshots sharing a field's truth must replace wholesale.** `state_sync`
    only placed rows — a same-cell local structure blocked `place_free` and
    left a phantom. Join-time application is raze-and-replace, not merge.
80. **Object references die before the node does.** Any long-lived pointer to
    a node the wire can free (mounts, focus targets, chest refs) must be
    cleared at every free site AND guarded at every consumer —
    `is_instance_valid` at the deref, not just the producer. `queue_free()`
    leaves the ref truthy until frame end; a missing-guard bug reads as
    per-frame freed-instance spam plus a wedged verb.
81. **Bound-state fields have a teardown contract.** When a status link
    (`mounted_by`, `job_site`, `carry`, `visible`) couples two entities,
    every path that retires, relocates, converts or frees either side calls
    the same unbind helper. New exit paths inherit the contract — grep the
    helper's call sites before adding a sibling, never inline a partial
    clear.
82. **Ledgers book actual debit, never declared cost.** `add_item` floors
    at zero, so `pay()` records `had - after`, not the price tag — an
    underfunded bag must never mint a refundable hold. Refunds draw from
    the recorded debit (FIFO tag match), and cap-full refuses BEFORE the
    request flies: a booked hold can never be evicted into a same-tag
    mis-settle.
83. **Throttles never gate hold-lifecycle verbs.** Claim/settle/release
    verbs self-guard on the live hold (`board_paid_remote` matches pid+id,
    first success erases) — a starved settle eats goods the keeper already
    shipped; a starved release squats the ask for its freshness window.
    Buckets belong on spammable requests, not on the verbs that free state.
84. **Every refused request echoes; every handshake flag needs a way out.**
    A throttle drop without a response wedges the waiting flag for the
    session (`mount_pending`, `board_paid_out`). The deny echo is part of
    the request (`mount_done(uid,0)`, `pay_rej`, `board_rej`), and a flag
    only a success can clear gets a self-heal lane (`unbind_retry_t`) or
    a reject path — never a silent hole.
85. **API names are probed, not assumed.** `server_relay` lives on
    `SceneMultiplayer`, not `ENetMultiplayerPeer` — a 10-line
    `get_property_list()` probe beat the runtime error. Godot API claims
    in a fix get the same treatment as data claims: verify the surface
    exists before wiring it.
86. **Untrusted-value aborts are a class with layers.** Coercing `int()`/
    `float()` was only layer one: typed function parameters
    (`world.generate(seed)`), `for ... in` on raw stored fields, `.split()`
    on dict keys, `has()`-gated iteration, and `bool()`/`== true` on
    foreign values all abort the same way. Closing the class means
    enumerating EVERY conversion surface, not just arithmetic reads —
    and migrate runs before load's guards, so it needs its own.
87. **Fixtures feed every abort shape, not the ones you fixed.** The
    hostile-save fixture missed seed/sp/key-type/iteration shapes because
    it was built from the fix list, not the failure taxonomy. When
    hardening a boundary, fixture the whole class: bad scalars, bad
    iterables, bad keys, bad tails, bad parents — or the next audit
    finds the layer you skipped.
88. **Row-tail reads abort at the highest unguarded index.** A
    `size() < 5` gate licenses `e[0..4]` only — the unconditional
    `e[5]` two lines later still crashes on the exact row the gate
    admitted (box_sync's sex field proved it). When a loop guards
    `size()`, every raw `e[N]` either takes `e.size() > N` or the
    gate rises to the deepest index the row actually touches.
89. **Wire handlers get the same boundary as saves.** Hardening
    load_game left `net.gd` running the identical `int()`/`float()`
    class the audit had just condemned — the trust boundary is the
    transport, not the file. Any boundary sweep greps BOTH
    directions of every sync verb before it closes, and fixtures
    drive hostile rows through the RPC handler itself, not just
    the coercion helper.
90. **Refusal precedes side-effects on bounded transfers.** A
    `to_box` that unbinds/drops the job then discovers a full box
    has already spent the kin's state. Capacity checks that can
    refuse go first in the function; the strip-row erase rides the
    same transaction so a failed lane can't orphan a uid.
