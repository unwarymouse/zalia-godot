# BOSS_CHAIN_PLAN — the BossDirector migration (plan only, no code yet)

> **CLOSED (session 31, 2026-07-13).** Every remainder below marked "STILL
> OPEN" / "Phase-5 remainder" / "Phase-7 remainder" has since SHIPPED and is
> code-verified: Phase-6 death exactness (strobe/chain-kill/_Boss_Explode +
> the arena_gate DSTR PC re-lock), the Node2D death ceremony + react_proj
> unification (BM1 + session-30 tails 8/9), the draw sweep (batch 3), fine
> anchors/side-flip (BossDirector.init_2b_xc, BM2), and the Ganon 3-form
> chain (W5-W7). The stale lines are kept as history; DEFERRED holds the
> citations.

Researched 2026-07-05 (session 17, Ultra pass — every claim below read from the
named GML this session). Scope: ARCHITECTURE §III.4's "Boss chain" step —
the shared boss frame, ArenaGate, camera lock, HP bar, death sequence, the
boss-anchor audit (weak pt #1), Node2D-boss adoption (weak pt #2), and the
draw-model sweep (weak pt #3). Replaces the 6-BOSS-1 main-level
approximation (arena seal + fixed 24f intro lock).

Sources read in full: `Boss_init_1/2/2a/2b`, `Boss_update_start/1/2/3/3a/3b/
4/5/end`, `Boss_HPBar_udp/draw`, `Boss_Roar_update`,
`Boss_play_battle_music`, `Boss_set_MusicBattle_props`,
`ArenaGateA_init1/init2/update/step`, `Horsehead_update` (the reference
per-boss brain), plus `init_vars_gob_1a` (EXPLODE_DELAY1) and
`meta/objects.json` (ids). Per-boss deep dives (Gooma/Barba/Ganon…) happen
in their own phases.

---

## §1 The GM boss frame (the model to port)

### 1.1 The per-boss update skeleton (Horsehead_update:1-20 — ALL bosses
follow it)

```
if (!Boss_update_1())      → EF11 only; exit     # waiting, or dying handled
Boss_HPBar_udp()                                  # HP bar refresh
if (!Boss_update_4())      → EF11 only; exit     # gates still closing
if (start_timer) { start_timer--; EF11; exit }   # per-boss intro delay
Boss_update_2()                                   # shared move/collide/death
if (!pending_death) { …per-boss brain… }         # attacks, strides, roar
```

`update_EF11` = the presentation tail (stun decrement + pose/palette/draw
refresh) — port equivalent: `vitals_tick()` + redraw.

### 1.2 Boss_update_1 / Boss_update_start — arrival and the seal

- `Boss_update_1`: not view-locked yet → `Boss_update_start()`; returns 1
  (run the duel) only while `view_lock_boss && !pending_death`;
  `pending_death` → `Boss_update_end()`, returns 0.
- `Boss_update_start` fires when the CAMERA CENTRE reaches the arena:
  `(viewXC() >> 3) == ((arena_x >> 3) - !g.view_dir_x)`. Then, ONCE:
  - `set_camera_xy(arena_x - viewW_(), viewYT())` and
    `g.view_lock_boss = 3; g.view_lock |= 3` (horizontal camera pin).
  - per-boss `start_timer`: **Rebonack 255 · Carock 64 · Barba 255 ·
    Thunderbird 144 · all others 0** (:12-26).
  - For every boss EXCEPT Thunderbird/ShadowLonk/Ganon (objects 34/35/36):
    `with (ArenaGate) sub_state = SUB_STATE_TRIG; g.pc_lock = 16777215`
    (full player lock) + clamps the fairy-rescue drop cell into the arena.
  - `Boss_play_battle_music()` — theme `_Boss01` by default
    (`Boss_set_MusicBattle_props` resolves intro+body tracks).

### 1.3 ArenaGate (object 221 ArenaGateA) — the physical seal

Spawned by `Boss_init_2` as a PAIR at `arena_xl - 8` and `arena_xr` with
`boss = <boss id>`. `DOOR_ROWS = (GROUND_Y - spawn_yt) >> 3`,
`DOOR_Y = spawn_yt`, `TIMING = 3` (init2:6-7, init1:19). Sub-state ladder
(ArenaGateA_update):

| state | behavior |
|---|---|
| OPEN | idle until the boss TRIGs it |
| TRIG | `tile_change_1a` SETS SOLID rows xl,(DOOR_Y+i*8) for DOOR_ROWS; timer = `(DOOR_ROWS << 1 << TIMING) + 1` |
| CLOS | every `1 << TIMING` (8) frames: one visual row + `aud_play_combo1(2)` clank |
| CLSD | 8f pause |
| DONE | **`Boss_update_4` sees DONE → `g.pc_lock = 0`** — control returns; the gate then WAITS for `!boss.state` (death) |
| DSTR (after boss death, +32f) | clears the solid rows, **re-locks `pc_lock = 0xFFFFFF`**, `_Open_LockedDoor` + `_EnemyDeath`, gate `state_EXPLODE` |
| step tail (explode done) | releases `view_lock_boss`, `ViewCatchUp_init()` (camera pans back to the PC), `pc_lock = 0`, re-enables room music |

KEY CORRECTION to the 6-BOSS-1 approximation: the intro lock is NOT a fixed
24 frames — it lasts exactly the gate-close duration
(`DOOR_ROWS*16 + 1 + 8` frames, arena-geometry dependent), and there is a
SECOND lock during the door-opening ceremony after the kill.

### 1.4 Boss_update_2/3/3a/3b — shared movement + stride legs

- `update_2`: EF11 → GOB_update_1 (pushback) → CS → `updateX()` (NO updateY
  — canon #5, bosses never fall) → shield-collision exit → GOB_update_2 →
  PC-touch → `Boss_update_5`.
- `update_3` (Horsehead 26 / Helmethead 27 pacing): re-face every 32 frames
  (Helmet always; Horse only when not attacking); `hspd = 0`; strides via
  `counter`: `update_3b` = while `counter & 127`: hspd = ±8 toward/away by
  counter bit 128, counter decrements every OTHER frame (`g.counter1 & 1`);
  `update_3a` = distance policy: |dist| ≥ 96 or ≥ DISTANCE1 → stride toward
  (`counter = 16|…`, away-bias rolls at `!(counter1 & 63) && rand()&3`);
  near + `!(rand()&7)` → maybe stride (bit 128 random) and return
  `!attack_state` → Horsehead enters DRAWBACK.
- Attack ladder (Horsehead): `attack_state` DRAWBACK → SWING → IDLE, each
  `DURATION1` frames; sword resolution via `GOB_sword_collision_1a` while
  attacking. (Quest-2 Horsehead projectile branch `f.quest_num > 1` — OUT
  OF SCOPE, seam only.)

### 1.5 Boss_update_5 / Boss_update_end — the death sequence

- `update_5`: anything killed the boss (`state != state_NORMAL` set by
  damage_gob) → hold `state = NORMAL`, `pending_death = 1`, `timer = 255`,
  `stun_timer = EXPLODE_DELAY1` = **127** (the dying strobe).
- `update_end` (via update_1 while pending_death, once stun expires):
  `despawn_all_goc()` (clear projectiles), `_StrikeEnemy`, **stop ALL music**
  (`audio_group_stop_all(1)`, block room+boss music), `state = state_EXPLODE`
  (the real explosion), and CHAIN-KILL every live gob slot + Spawners
  (`damage_gob(id, max(hp,0))`) — the room-clear.
- After that, the ArenaGate's DONE→DSTR arc runs the door-opening ceremony
  (1.3) and the camera catch-up.

### 1.6 Boss_HPBar — the boss's own HP bar (NOT a HUD element)

- `udp`: `units_full = hp div (dl_HP[HP_IDX] div 8)`, clamp 1..8 while
  alive (ShadowLonk/Ganon3 read `dl_HP_DEFAULT`); recently-hit strobe:
  `HPBar_timer & 4` → C_ORG4 else C_RED3.
- `draw`: a VERTICAL stack of 8 units (sprite 525 stretched 8×5, 7px pitch,
  +1 on the last) at `viewXL + HPBar_XOFF` (arena-left-relative:
  `max(0,(viewW-arena_w)>>1) + 16`), `viewYT + 110`; full = red (strobe
  orange), empty = C_WHT1; Ganon2 variant (left-pad, all-or-nothing).
- PORT NOTE: the port's HUD boss bar (hud.gd `_draw_boss_bar`) is the
  labeled divergence — Phase 4 replaces it with this boss-side bar.

### 1.7 Misc

- `Boss_Roar_update`: every 255f, gated by `g.mod_BossRoar` (default value
  to derive at implementation; if 0, omit with a note).
- Boss anchors: data-spawn places the boss; `Boss_init_2` computes
  arena_xl/xr by SOLID-SCANNING the room around `arena_x` (spawn `_Arena_x`
  prop or room mid `rm_w_`); `Boss_init_2b(off)` re-anchors the boss to
  `arena_x + off*dir-away-from-PC`, keeping the placement y. THIS is the
  boss-anchor audit's mechanism (weak pt #1): the port's frozen offsets
  (Horsehead −8,−24; Thunderbird −40; boss3 −16) must be re-derived from
  each boss's `Boss_init_2b` argument + GROUND_Y math.
- `Boss_init_1`: GROUND_Y = page-bottom − 24 refined by `get_ground_y`
  (init_2a); pending_death=0.

---

## §2 Port-state audit (2026-07-05)

- 9 boss scripts: 6 on GameObj (Horsehead, Helmethead, Rebonack, Carock,
  Gooma, ShadowLonk — share `boss_death_tick()`/`die_start`), 3 plain
  Node2D (Barba, Thunderbird, Ganon — own hurt()/free paths, weak pt #2).
- No Waiting/ViewLock/Intro states anywhere: bosses fight the moment the
  scene loads. No ArenaGate objects. No camera lock. No per-boss
  start_timers. No boss-side HP bar (HUD divergence instead). Death =
  port's own EXPLODE→DROP pipeline (GameObj), no music stop, no room
  chain-kill, no gate ceremony.
- 6-BOSS-1 (main.gd): boss-in-room seals exits + one-shot 24f full-lock —
  a placeholder for 1.2/1.3, to be REPLACED by the real gate handshake.
- Only Horsehead is GM-exact in draw/anchor (weak pt #3).

## §3 Target design

`scripts/boss_director.gd` (RefCounted, facade-forward like
Motion44/Health): owned by each boss, holding the shared frame —
`arena_x/xl/xr/w`, `ground_y`, `start_timer`, `pending_death`, the HP-bar
state, and the lifecycle FSM:

```
WAITING → (camera centre reaches arena_x)
SEAL    → camera pin + gates TRIG + pc_lock + battle music
        → (gates DONE) pc_lock lifts
INTRO   → start_timer countdown (0 for most bosses)
DUEL    → per-boss brain runs
DYING   → 127f strobe (pending_death)
CLEAR   → room chain-kill + music stop + EXPLODE
CEREMONY→ gate DSTR arc (re-lock, doors open, sounds, camera catch-up)
DONE
```

`scripts/arena_gate.gd`: a real node owning its tile columns
(`TileWorld`-mediated solid writes — mutation stays in TileWorld per the
contract), the close/open animation + sounds, and the pc_lock handshake.
Camera pin + catch-up live in main (the SceneDirector's camera is already
there); `Events.boss_defeated` replaces `_had_boss` diffing when the
ceremony lands.

## §4 The phases (each = plan-gate → code → suite green → soak → playtest)

| # | Phase | Contents | Felt? |
|---|---|---|---|
| 1 | Director skeleton | boss_director.gd FSM + the 6 GameObj bosses adopt the skeleton (update_1/4/start_timer head order); main's 6-BOSS-1 seal stays as the gate stand-in; probe: ladder order + start_timer table (255/64/255/144/0) | barely (intro delays appear) |
| 2 | ArenaGate | arena_gate.gd + Boss_init_2's solid-scan arena + gate pair spawn; the real close (rows, 8f cadence, clanks) and pc_lock handshake; REMOVE the main-level seal/24f lock; probe: close duration = DOOR_ROWS*16+9, lock lifts on DONE | **yes** — the trap slams shut |
| 3 | Camera arena lock | set-once + pin while sealed; ViewCatchUp pan-back after the ceremony | yes |
| 4 | Boss HP bar | boss-side vertical 8-unit bar (unit math + hit strobe); delete the HUD divergence bar | yes |
| 5 | Anchor audit (weak #1) | derive every boss's Boss_init_2b offset + GROUND_Y placement from its init GML; unfreeze Horsehead's −8,−24 with the derivation; fix Thunderbird/boss3 hand offsets | placement fixes |
| 6 | Death exactness | 127f dying strobe → music stop + GOC despawn + room chain-kill → EXPLODE → gate ceremony; defeat flags/respawn classes re-checked (Horsehead/Helmethead re-fight pre-crystal = respawn_type 3, already ported) | **yes** — the NES kill beat |
| 7 | Node2D bosses (weak #2) | Barba, Thunderbird, Ganon onto GameObj + the director (their own sub-plans; Ganon's 3-form chain is the largest) | regression-risk gate |
| 8 | Draw-model sweep (weak #3) + stride verification | per-boss draw_gm layers/origins vs GM; Boss_update_3/3a/3b cadence probes (stride 8-speed, half-rate decrement, re-face every 32) | polish |

Order rationale: 1→2→3 build the "trapped in the arena" arc end-to-end;
4/5/6 are independent fidelity chunks; 7 is the long tail; 8 closes the
weak-point ledger.

## §5 Verification

- Probes (probe_enemy_ai's boss section, or a boss block in probe_ui-style
  detached tests): director ladder order; start_timer table; gate close
  duration math; pc_lock lift on gate-DONE; 127f dying strobe; room
  chain-kill; HP-bar unit math (`hp div (row/8)`, clamp 1..8).
- Soaks: PalcA_012 (Horsehead), PalcA_0xx (Helmethead), the Rebonack/
  Carock/Gooma rooms; assert QUIT-clean + the boss group lifecycle.
- Playtest gates per phase — every phase from 2 on is felt.
- DEFERRED updates: quest-2 Horsehead projectiles (seam), mod_BossRoar
  default derivation, Ganon2 arena special-case (until Phase 7).

---

## §6 Screenshot-pass punch-list (2026-07-05, session 18)

User GM captures of the PalcA_012 arena
(`screenshots/game_maker_screenshots/ss_05_13/palace1_boss*.png`) vs port
shots (`05_13_31/32/33.png`). Findings, each source-verified this session:

1. **Gate draws in raw WRB (port)** — GM `ArenaGateA_draw` [V] stacks
   `counter` copies of sprite 17 `spr_arena_gate_piece_1a_WRB` from
   `DOOR_Y + GATE_SPR_H/2` under the object palette **PIa = PI_MOB_ORG**
   (`GameObjectData_Create:69,363-367` [V]) — the pink/salmon slats in the
   GM shots are the ORG dungeon-set remap of the WRB base art. GM draws
   NO head piece (HEAD_SPR 16 defined in `ArenaGateA_init1` but unused by
   the draw). Port `arena_gate.gd` geometry already matches (4px pieces
   at `2 + i*4` ✓); **fix = mob-ORG dungeon swap material + drop the head
   draw. → THIS BATCH.**
2. **No battle music (port)** — `Boss_update_start` calls
   `Boss_play_battle_music()`; theme `_Boss01` resolves to sound 24 =
   `mus_Boss_Battle_1a.ogg` in the default audio set, no intro track
   (`Audio_Create:1683-1690` [V]; `Boss_set_MusicBattle_props` [V]).
   music.json lacks every code-triggered theme → **extend
   `extract_music.py`** (also export `_Boss_Explode`, `Audio_Create:207`,
   for Phase 6). BossDirector plays `_Boss01` at SEAL; the room theme
   resumes after the gate ceremony (ArenaGateA step tail). → THIS BATCH
   (seal play + post-ceremony resume); the death music-stop
   (`audio_group_stop_all`) stays Phase 6.
3. **Death in the boss room leaves it stale (port)** — GM death re-enters
   the scene via the NextLife chain → full `g_Room_Start` re-init (gates,
   boss, camera, brightness). Port `player._die_respawn` teleports in
   place, so closed-gate SOLID cells persist = softlock risk. **Interim
   fix THIS BATCH:** death → SceneDirector full scene rebuild
   (`_show_scene(idx)` + entry-cell respawn) + lives−1 (GM built-in
   `lives`; the HUD already displays it). DeathScreen/GameOver/Continue
   presentation remains UI Phase I; boss-death-sequence exactness
   remains Phase 6.
4. **Horsehead airborne at fight start** (port 32/33 vs GM grounded) —
   live evidence for Phase 5's anchor audit (`Boss_init_2b` offset +
   GROUND_Y placement). No change this batch; Phase 5 unfreezes the
   frozen (−8,−24) with the derivation.
5. **HUD "BOSS" bar still present (port)** — Phase 4 replaces it with the
   boss-side vertical 8-unit bar (§1.6). The GM capture adds one ordering
   fact: the bar is already visible DURING the gate close (matches §1.1 —
   `Boss_HPBar_udp` runs before the `Boss_update_4` gate check).

### §6 round 2 (2026-07-05 playtest, `port_screenshots/New folder/`)

6. **Gates STILL invisible in play** (`palace_boss.png`) — the pieces draw
   but the ArenaGate node carries no z_index: tile layers render at z 0+
   (FG at 60+), sprites at 45-50, so the doorway's background tiles paint
   over the gate. Fix: gate z into the sprite band. → THIS BATCH.
7. **Wrong clank** — GM's per-row close sound is `aud_play_combo1(2)` =
   `_BridgeCrumble` + `_CursorSpellMenu` TOGETHER (aud_play_combo1.gml
   case 2 [V]); the port played "_StrikeSolid". → THIS BATCH.
8. **Death must refill MAGIC too** (`palace1_diedOnBoss.png`) — GM
   NextLife-from-DEAD restores both stats (`g_Room_Start:362-367` [V]:
   `f.hp = max; f.mp = max`). Port death_refresh adds `mp = MP_MAX`.
   → THIS BATCH.
9. **SHIELD red tunic missing** (`palace1_shield_no_palette.png`) — GM PC
   palette index = PC1 + `sign(f.items & 8192) + sign(g.spells_active & 1)`
   (`update_Pallete_1a:23,62` [V]; bit 8192 = the RING) → PI_PC2 (one) /
   PI_PC3 (both). PC2/PC3 colors are p_init constants (PAL_SET_PC_1 —
   NOT skin-derived; GM only replaces the PC1 slot with the skin palette,
   `p_Room_Start:162-164` [V]). Port: swap the player's material c_to per
   the same rule (colors from the new dark-palette extraction). → THIS
   BATCH.
10. **LockedDoor floats** (`palace1_key_door_off_center.png`) — GM
    `LockedDoor_init2` [V] GROUND-SNAPS the door: `GROUND_Y =
    get_ground_y(...); spawn_yt = GROUND_Y - 48; set_xy(x, spawn_yt+8)` —
    a 48px door standing on the floor; palette PI_MOB_ORG; draw = sprite
    711 `spr_Locked_Door1A` twice at ±openYOff (halves split on open) +
    the pose sprite (712/713). Port: ground-snap in place_px, 48px body
    (6 solid rows), mob-ORG material, halves-split draw. → THIS BATCH.

### §6 round 3 (2026-07-05 playtest, `port_screenshots/n2/`)

11. **Horsehead airborne — Phase-5 derivation DONE for him**: `Boss_init_2b(-1)`
    [V] resolves arg −1 to |x − arena_x| (keep the distance), then
    `set_xy(arena_x + dist·away-from-PC, y)` — **X flips sides, Y is
    untouched**: his height = the raw data spawn. PalcA_012 numbers: spawn
    (512,168) + HH 48 → feet 216 = EXACTLY the real floor (tile solids row
    27; the soak's "ground=192" is the director's scan value, floor =
    +24). The frozen (−8,−24) — calibrated against a pre-rewrite draw —
    now LIFTS him 24px into the air. Fix: place at the RAW data coords.
    The side-flip (enter from the right → boss re-anchors left) is the
    Phase-5 remainder (DEFERRED note).
12. **Gates invisible + "not aligned with the floor"**: GM pair (xl−8, xr)
    with the port's recentred arena scan (arena exactly view-wide: [144,
    624]) puts both 8×4 piece columns exactly OUTSIDE the pinned view.
    Port fix: gates at (xl, xr−8) — one piece-width INSIDE the view (the
    look the user's GM captures show) — until Phase 5's arena-scan audit
    re-derives Boss_init_2's exact xl/xr. Piece stack shifted −2 (GM
    draws centre-origin pieces at DOOR_Y+2+i·4 → coverage [DOOR_Y,
    GROUND]; the port's top-left draw at 2+i·4 poked 2px into the floor).
    Gate span now boss.yt → floor (the +24 compensation folds into the
    raw-spawn fix). Clank verified GM-correct (combo1(2) sounds; sound 53
    = snd_Crumble_Bridge_1a = the port's file) — if it still reads wrong,
    need the user's description of expected vs heard.
13. **Phase 4 boss HP bar SHIPS (Horsehead)**: in-world vertical 8-unit
    bar per §1.6 — viewXL + max(0,(viewW−arena_w)>>1)+16, viewYT+110,
    unit = sprite 525 stretched 8×5 at 7px pitch (+1 last), full C_RED3 /
    hit-strobe C_ORG4 (HPBar_timer & 4) / empty C_WHT1, units =
    `hp div (max div 8)` clamp 1..8 while alive; drawn only once sealed
    (HPBar_udp runs after update_1 passes). HUD `_draw_boss_bar` DELETED.
    Other bosses adopt on their playtests (Phase 7 tail).
14. **Hold-item pose faces a fixed +1** (`3_link_facing_wrong_way.png`) —
    `PC_udp:40-42,138-141` [V]: while holding, `Draw_xscale1 =
    HoldItem_X_SCALE` = 1 (`PC_init:389`), NOT the walk facing. Port:
    the hold pose draws unmirrored.
15. **Dark class went stale on room transitions**
    (`1_palace1_candleroom_lit_no_candle.png`) — `_travel` and
    `_travel_from_ow` swap scenes without `_show_scene`, so `_dark_class`
    kept the previous room's value (death→`_show_scene` worked — the
    user's shot 4). Fix: the dark-class + brightness reset live in
    `_apply_backdrop()`, the per-scene choke point all three paths call.
16. **LockedDoor still floats when the data spawn is INSIDE the wall**
    (PalcA_041 door at (288,120) = row 15 = solid wall; gap rows 21-26,
    floor 27): `get_ground_y` [V] SKIPS the leading solid run (in-solid →
    open resets the search) then returns the next solid's top. Port scan
    is now two-phase: exit solids, then fall to the floor → yt = 216−48
    = 168 = the gap exactly.

### §6 round 4 (2026-07-05 playtest, `port_screenshots/n3/`)

17. **Torches DARKEN with the room** — I had wrongly exempted them:
    `GO_pal_qual_lit` [V] lists 196/198/151/199/48/217/236-239 — NOT
    218/219. Unlit torches in a dark room render under the dark BGR1
    (`Torch.set_room_light`, swept by `_apply_room_light`).
18. **Pre-lit `_Lit` torches extracted** — `data_spawn(..., "_Lit")`
    (427 across the game; e.g. all four in PalcA_006): extract_spawns now
    emits `lit: true` → "always bright" dark-class rooms start at MAX
    (the elevator room + bridge room reports).
19. **Torch pedestal snap** — spawns are authored 8px into their support
    (PalcA_006: body 192..208, pedestal top 200; GM renders the stand ON
    it): the ART (and flame) lift by `support_top − body_bottom`
    (clamped −8..0); the walk-by body box stays at the data.
20. **Hold pose = ALWAYS HOLD_ITEM1** (`PC_update_hold_item:28` [V]) —
    the port's wide/narrow heuristic picked the HOLD3 column for small
    items (the wrong-facing candle grab). Heuristic deleted.
21. **Item drops fall** — GM Items are gravity GOBs; port ItemPickup adds
    a simple fall (0.25/f accel, cap 7, land on solid) so PBags/jars no
    longer float (approximation; 4.4-exact fall = follow-up if felt).
22. **Gates back at the GM-exact (xl−8, xr)** — with the raw boss spawn
    the arena scan yields xl=160/xr=608, so the GM positions are now
    IN-frame (152-160 / 608-616); this also answers the round-3 "one
    tile off".
23. **Phase-6 partial**: boss death now stops ALL music (room theme only
    returns after the ceremony) + fires the death screen-flash; the
    gates EXPLODE (16f poofs) instead of vanishing; the camera holds the
    arena position after the fight and pans back only while the player
    moves (GM: the release just re-enables normal follow — no auto
    re-centre). STILL OPEN for full Phase 6: the 127f dying strobe, the
    room chain-kill, the gate-opening pc re-lock, `_Boss_Explode` jingle.
24. **Bridge crumble DEFERRED to its own slice**: GM crumble tiles run on
    the `dg_tile_anim` subsystem (PC_update_1c:64-131 [V] allocates an
    anim slot per 2×2 block; the cadence/frames live in the tile-anim
    driver — unresearched). The port's 18f-vanish stays until that slice;
    logged in DEFERRED.

### §6 round 5 (2026-07-05 playtest, `port_screenshots/n4/`)

25. **204 spawns recovered** — extract_spawns' evaluator mangled trailing
    `_a++` inside sub-expressions (`x3 + (_dist * _a++)`: the `+\\s` split
    ate the second plus): +103 torches (the missing left-side mounts,
    e.g. 4 of PalcA_010's 6), +Bots/Bagins/SpDrA... skips 226 → 14.
26. **Boss death ceremony implemented** (`state_EXPLODE_step` [V] +
    `Boss_update_end` [V]): 127f strobe → `_StrikeEnemy` + music stop +
    room CHAIN-KILL (non-boss gobs die) → 255f explosion shower (poofs at
    pseudo-random body offsets every other frame) with screen flash +
    `_Boss_Explode` at timer == 104 (`BOSS_DEATH_FLASH_CUE`,
    g_Create:1948) → free. probe_enemy_ai literal updated (127+255).
    Screen shake (mod_ScreenShake) skipped — polish note.
27. **Gate door top = the GM find_row_solid scan** (ArenaGateA_init2 [V]):
    scan UP at the gate column from above the floor to the lintel, +8
    below it — the round-5 "one tile higher" report.
28. **Camera catch-up direction rule** (round 5 §8): the held view pans
    only while the player moves TOWARD it (GM: holding left with Link
    right of centre); moving away keeps it held.
29. **Crystal rite**: music stops at the touch and returns when the rite
    completes (CrystalHolder_update cases 1/4 [V]). NOTE: a save that
    already completed the palace starts the statue pre-filled (GM
    f.crystals bit does the same) — the user's "no ceremony" report is
    likely the existing save; verify on a fresh file.
30. **Geldarm** (user report): draws BEHIND the ground
    (`GO_depth_init(177/241)` [V] = between the BG tile slots → port z
    −1, maker-z preserved through the dispatch); hit model corrected —
    while SCRUNCHING the column has NO hitbox (`canDrawScrunchHB = 0`,
    Geldarm_update:1,37 [V]) so Link slips under; the 9×9 HEAD box
    always collides (sword + touch).
31. Bubble "pops in out of nowhere" (PalcA_010) — PRXM stream-in distance
    vs GM: DEFERRED (needs the update_go_spawn proximity derivation).

---

## §7 BOSS FIDELITY BATCH 1 (2026-07-08, session 22c) — Phase 4-tail / Node2D vitals / director adoption

Research this session (GML re-read from `ZALiA-src`): boss `data_go_prop2`
rows resolved through `dl_HP`/`dl_XP`; `Boss_init_2b` anchor formula; the 6
GameObj bosses already ride `BossDirector` (seal/camera-lock/gates) but only
Horsehead draws the boss-side HP bar; the 3 Node2D bosses
(Barba/Thunderbird/Ganon) bypass the director entirely and carry badly-wrong
vitals.

**GM boss vitals (prop2 → dl_HP/dl_XP):** Horsehead 32/100 (PalcE rematch
56/150), Helmethead 48/200, RebonackB 48/301 (v2 192/500), Carock 16/300
(v2 20/400), Gooma 144/400 (v2 576/1200), **Barba 192/600**, **Thunderbird
192/900**, ShadowLonk 8/150, Ganon3 24/0 (Ganon2 xp 900). The Node2D trio's
port values (Barba 16, TB 24, Ganon 32) are ~12× too weak, and they take
flat `Player.SWORD_POWER=2` instead of the real `dl_ATTACK_DAMAGE[atk_level]`.

**`Boss_init_2b(off)` (anchor):** `off==-1` → `off = abs(x-arena_x)` (keep the
raw distance); `_DIR = sign(pc.x < arena_x)`; `set_xy(arena_x + off*_DIR, y)`
— **X flips to the far side from the PC, Y is the raw data spawn**. Rebonack
`off = (arena_w>>1) + 40·sign(arena_w==PAGE_W)`; Thunderbird
`off = viewW_()+ww+16` (enters from OFF-SCREEN).

### Batch scope (this session)

- **B1 — Phase 4-tail HP bars.** Helmethead / Rebonack / Carock / Gooma /
  ShadowLonk `_draw` each call `director.draw_hp_bar(self)` (Horsehead is the
  reference). Vitals verified against the table above (correct already).
- **B2 — Node2D vitals/damage/XP.** Barba 192 hp / 600 xp; Thunderbird 192 /
  900; Ganon keeps the port's single-form model but takes the Ganon3 24 hp
  and awards 900 (Ganon2). All three deal sword damage via
  `Player.sword_power()` (the attack table), not `SWORD_POWER`.
- **B3 — director adoption (seal + camera lock + boss HP bar).** Each Node2D
  boss gains `var director := BossDirector.new()` + the fields the director
  reads (`xl`, `yt`, `solid`, `solid_w`, `solid_h`, `position`, `cur_hp`,
  `max_hp`); `tick()` gates the AI behind `director.frame_gate(self, player)`
  and `_draw()` calls `director.draw_hp_bar(self)`. `gates_enabled`: Barba
  true, Thunderbird/Ganon false (GM objects 34/36 skip the gate); `start_timer`
  Barba 255 / Thunderbird 144 / Ganon 0. main.gd's `_boss_cam_pin` and the
  arena-gate death handshake (`b.dead`) wire in automatically — no main change.

### DEFERRED to a Phase-7 remainder (documented, higher regression risk)
- Full GameObj death ceremony for the Node2D trio (127f dying strobe → room
  chain-kill → EXPLODE shower → gate DSTR): they keep their own `queue_free`
  death for now; the arena gate still opens on `b.dead`.
- Ganon's real 3-form chain (Ganon1 pig → Ganon2 → Ganon3) — the port is a
  single form.
- Fine anchor derivation for Thunderbird's off-screen entry + Rebonack's
  `_DIST` (the port placements read acceptable; §5 remainder).

### §7 STATUS — BATCH 1 SHIPPED (2026-07-08, suite 7/7 green)
- **B1 done**: Helmethead/Rebonack/Carock/Gooma/ShadowLonk `_draw` now call
  `director.draw_hp_bar(self)` (all 6 GameObj bosses show the boss-side bar).
- **B2 done**: Barba 192/xp600, Thunderbird 192/xp900, Ganon 24/xp900; all
  three deal `Player.sword_power()` damage (was flat SWORD_POWER=2, and HP was
  ~12× too weak).
- **B3 done**: Barba/Thunderbird/Ganon each own a `BossDirector` (fields
  xl/yt/solid added) — `frame_gate` seals + camera-pins + (Barba) gates +
  (start_timer 255/144/0), `draw_hp_bar` in `_draw`. main.gd's `_boss_cam_pin`
  and the arena-gate `b.dead` handshake wire in unchanged. Soaks: Thunderbird
  `BOSS_SEAL arena_x=512` + Ganon `BOSS_SEAL arena_x=308` fire clean, no errors.
- **B4 done**: probe `_boss_fidelity_checks` (HP-bar unit math + Node2D vitals +
  director gate flags); full suite 7/7 + boss soaks green.
- **PLAYTEST FLAG**: Barba (PalcF_033) did not seal in the headless walk-soak
  (a lava-room traversal artifact — the autostab-walker can't cross to the
  arena centre; no crash/softlock). Barba is the only Node2D boss with gates
  enabled — verify its seal + gate close/open + HP bar directly in-game.
- **STILL DEFERRED (Phase-7 remainder)**: full GameObj death ceremony for the
  Node2D trio (127f strobe / room chain-kill / EXPLODE shower / gate DSTR — they
  keep `queue_free` death; the gate still opens on `b.dead`); Ganon's real
  3-form chain; fine anchors (Thunderbird off-screen entry, Rebonack `_DIST`).

### §7 BATCH 2 — Node2D death ceremony (2026-07-08, suite 7/7 green)
- BossDirector gained `start_death`/`death_tick`/`death_draw` mirroring
  GameObj.boss_death_tick (127f strobe → music-stop + room chain-kill → 255f
  EXPLODE shower + flash/_Boss_Explode at cue 104 → free; gate opens on
  `boss.dead`). Deliberate second copy for the non-GameObj trio.
- **Barba + Ganon** call it on death (terminal palace bosses). **Thunderbird**
  keeps its immediate ShadowLonk transition (a chained fight, not a room-clear).
- probe `_boss_fidelity_checks` drives the full ceremony (strobe→explode→free).
- **DEFERRED (documented):** Ganon's real 3-form chain — the GM Ganon is 1878
  lines across Ganon1/2/3 + ~40 sub-scripts (battle phases, proj-rain, slime,
  fire, skull hitboxes); a ZALiA-original endgame content project, not polish.
  The port keeps a playable single-form Ganon (now 24 hp + ceremony) in each of
  its 3 rooms. Fine anchors (Thunderbird off-screen entry, Rebonack _DIST) also
  deferred (low value, regression risk without visual verification).
