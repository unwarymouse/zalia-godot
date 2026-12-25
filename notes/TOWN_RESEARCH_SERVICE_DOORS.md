# TOWN RESEARCH — SERVICE NPCs & the SCRIPTED DOOR-OPEN CEREMONY (NPC_4 / NPC_5)

Research domain: the healer / magic / save ladies + wise-man's-daughters that
walk to a door, open it, go in, and come back out (`TownA_001` = Rauru et al.).
This owns the NPC's door **animation** + the `door_exit_inst.open` toggle; the
Exit's **routing** is teammate 2's; the NPC roster/**dialogue text** is
teammate 1's.

**Status: RESEARCH COMPLETE.** Every claim below is `[V]` (read from decompiled
GML) unless marked `[P]` (also pinned by a port probe — none here, no probe
covers the ceremony) or `[?]` (inferred, backlog only). NO CODE was written.

Ground-truth object ids (`extracted/meta/objects_order.txt`): **NPC_4 = obj 140**,
**NPC_5 = obj 141**. Both bind the SAME scripts:
`GameObjectData_Create.gml:701` and `:707` →
`data_go_scr(o_name, 861, 862, 871, 872, 866)` =
`NPC_init1` / `NPC_init2` / **`NPC_4_update`** / `NPC_4_udp` / `NPC_draw`
(script ids resolved via `extracted/meta/scripts_index.json`). The
`object_index == NPC_4` vs `== NPC_5` branches inside `NPC_4_update` are the
only behavioral fork. `[V]`

---

## PART 1 — GM BEHAVIOR SPEC

### 1.0 Constants (all `[V]`)

| Symbol | Value | Source |
|---|---|---|
| `hspd_PACE` | **8** = 0.5 px/f (4.4) | `init_vars_NPC.gml:2` |
| `DOOR_W` | **16** | `init_vars_NPC.gml:17` |
| `DOOR_H` | **32** | `init_vars_NPC.gml:18` |
| `door_draw_state_CLOSE / OPEN1 / OPEN2` | **1 / 2 / 3** | `init_vars_NPC.gml:19-22` |
| `door_draw_state` init | CLOSE (1) | `init_vars_NPC.gml:23` |
| `pc_can_enter` init | 0 | `init_vars_NPC.gml:10` |
| `mod_HEAL_NPC_DELAY1` | **1** (line 81 overrides line 80's 0) | `init_mod_control_props.gml:80-81` |

`hspd = (hspd_PACE * facing_dir) & 255` → facing +1 → 8 (+0.5 px/f); facing −1 →
248 (−0.5 px/f). This is the ONLY walk speed in the whole ceremony. `[V]`

### 1.1 Door geometry (set once in `NPC_init2.gml`, `isVal(object_index,140,141)` branch :174-213)

```
GROUND_Y = (((spawn_yt>>8)+1)<<8) - 24            (init2:19)  → ceiling of the
GROUND_Y = get_ground_y(x, GROUND_Y, -1, GROUND_Y) (init2:20)  spawn's 256-band,
                                                                minus 24, snapped
                                                                to real ground
DOOR_XL = xl - (DOOR_W - ww)                       (:176)  ww = body width (16)
DOOR_XR = DOOR_XL + DOOR_W                          (:177)
DOOR_XC = DOOR_XL + (DOOR_W>>1)                     (:178)  door centre x
DOOR_YT = GROUND_Y - 8 - DOOR_H                     (:179)
DOOR_YB = DOOR_YT + DOOR_H                          (:180)
DOOR_YC = DOOR_YT + (DOOR_H>>1)                     (:181)
door_draw_x = DOOR_XC ; door_draw_y = DOOR_YC       (:182-183)  pinned, never re-set
DoorHB_XL = DOOR_XC - (DOOR_W>>1)                   (:198)  = DOOR_XL
DoorHB_YT = (GROUND_Y + 8) - DOOR_H                 (:199)  NB: +8, 16px BELOW DOOR_YT
```
With `ww == DOOR_W == 16`, `DOOR_XL == xl` (the `(DOOR_W-ww)` term is 0). So the
door box coincides with the NPC body-left; DOOR_XC = xl + 8. `[V]`

**Door palette** (:184-197): the door probes the room for the town-door tile
pair — `_TSRC1 = 216`, `_TSRC2 = 217` — via
`tile_find_depth_by_tsrc((DOOR_XC>>3)-1, DOOR_YC>>3, 7, 216, 217)`, maps the
found tile depth → `DOOR_PI` / `DOOR_PI_PERMUT` through `p.dg_depth_pi`; falls
back to `global.PI_BGR2` if no such tile. So the door art recolors to match the
house tiles behind it. `[V]`

**NPC_5 extra init** (:200-213):
```
door_exit_inst = collideRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, 294)  (:202)
if (door_exit_inst == -4) door_exit_inst = 0                                  (:203-206)
spawn_xl = xl ; spawn_yt = yt - 8                                             (:207-208)
_xl = spawn_xl ; _yt = spawn_yt      (final placement is 8px higher)          (:209-210)
counter  = 128                        (starts INSIDE, hidden)                 (:211)
timer_a1 = 144                        (2.4 s before first emergence)          (:212)
```
So **only NPC_5 finds a co-located Exit (obj 294)** by rect-overlap; NPC_4 has
`door_exit_inst = 0` (from `init_vars_NPC.gml:29`) and never toggles a real
exit. NPC_5 boots in the `counter==128` "inside, waiting to emerge" state — it
is the door the PLAYER walks through; the lady lives inside and only comes out.
`[V]`

### 1.2 The `counter` state model (`NPC_4_update.gml`, read line-by-line)

`counter` is the ceremony phase. Distinct regimes, in dispatch order:

- **`is_talking` gate (:1-40)** — while this NPC owns the open dialogue box and
  `gui_state == DIALOGUE1`: `hspd = 0`, PC is faced toward the NPC
  (`global.pc.xScale = sign_(x - pc.x)`, :31), `update_EF11()`, `exit`. Inside
  this, per object:
  - **NPC_4 (:9-19):** if `timer_a1` is counting, decrement; when it hits 0,
    `facing_dir = sign_(DOOR_XC - x)` and `counter = -1` (begin the walk-to-door).
    `timer_a1` was seeded to **6** by `NPC_activate_dialogue.gml:13-16`
    (`mod_HEAL_NPC_DELAY1` is 1 & object is NPC_4). So the lady stands and greets
    for 6 frames, then pivots toward her door. `[V]`
  - **NPC_5 (:20-25):** if the spawn's quest is complete
    (`quest_is_complete(dk_spawn + "_Quest_ID")`), `counter = -1`. i.e. the
    wise-man's-daughter only starts the exterior walk-out ceremony once you've
    got her father's spell; otherwise she stays inside forever. `[V]`
- **`counter == -1` : APPROACH / pace to door (:41-61)** — face the door,
  `hspd = (hspd_PACE*facing_dir)&255`, `updateX()`, update CS. Take the leading
  CS edge (`csLft2X` if moving left else `csRgt2X`) and when it enters the door
  hitbox span (`wINw(_X, 1, DoorHB_XL, DOOR_W)`, :57) → `counter = 1`. `[V]`
- **`counter in [1,127]` : OPEN + STEP-IN + SERVED window (:63-135)** — the main
  ceremony. Detailed table in §1.3. `[V]`
- **NPC_5 despawn shortcut (:136-144):** if `object_index==NPC_5 && counter!=128`
  and the PC has left view (`in_despawn_dist`, = |x-view| > 352,
  `in_despawn_dist.gml`), snap `counter = 128, timer_a1 = 255` — she pops back
  inside if you wander off. `[V]`
- **`counter == 128` : INSIDE, waiting to emerge (:145-171)** — decrement
  `timer_a1`; once 0 AND `abs(pc.x - x) < 96` (PC nearby), re-place at the door
  and step to `counter = 129`:
  - non-Moa/Girubokku: `set_xlyt(id, DOOR_XC - ww_, GROUND_Y - 8 - hh)` (:160) —
    stands one body-height above the ground, at the door.
  - NPC_5 also re-faces the PC (`facing_dir = dir_to_pc(id)`, :164).
  - `door_draw_state = OPEN1`, `counter++`. `[V]`
- **`counter > 128` : COME-OUT (:172-226)** — door re-opening cycle + walk back
  down to the floor. Table in §1.3. `[V]`
- **`counter == 0` : IDLE PACE (:227-256)** — the resting/idle state. If the NPC
  has drifted ≥ 40 px from `DOOR_XC` in its facing direction and no timer is set,
  seed `timer_a1 = 64` (pause 64 f, hspd 0); otherwise pace at `hspd_PACE` toward
  facing; on timer expiry re-face the door. `updateX(); update_EF11();
  NPC_update_2()`. This is the "wanders near her door" loiter. `[V]`

Note `counter` is initialised to 0 for NPC_4 (idle-pacing) via the framework
default; NPC_5 is forced to 128 in init2 (starts inside). `[V]`

### 1.3 PHASE-BY-PHASE TIMELINE (the deliverable table)

All frame numbers are the value of `counter` on the frame the effect happens.
"door" = `door_draw_state`. "open" = `door_exit_inst.open` (NPC_5 only —
NPC_4's is 0/no-op). Walk speed is always `hspd_PACE` = 0.5 px/f. Source lines
are `NPC_4_update.gml`.

| counter | phase / action | door | open | walk | src |
|---|---|---|---|---|---|
| talk +0..5 | GREET: stand, face PC, `timer_a1` 6→0 (NPC_4) | CLOSE | 0 | 0 | :10-18 |
| **−1** | APPROACH: pace toward door until leading CS edge enters DoorHB | CLOSE | 0 | 0.5 | :41-61 |
| **1** | door art set CLOSE; re-face door; hspd 0 | **CLOSE** | 0 | 0 | :73-76,93-96 |
| **16** | door art → OPEN1 (half) | **OPEN1** | 0 | 0 | :77-79 |
| **32** | door art → OPEN2 (full) | **OPEN2** | 0 | 0 | :81-83 |
| **33–63** | STEP-IN: walk INTO the doorway at 0.5 px/f; every 8th frame `(counter&15)==7` rise `y -= 4` (:107-113). (skipped for Moa/Girubokku) | OPEN2 | 0 | 0.5 | :105-113 |
| **64** | `pc_can_enter = 1`; **`door_exit_inst.open = 1`** (NPC_5) | OPEN2 | **1** | 0 | :114-121 |
| 65–111 | SERVED WINDOW: NPC hidden inside; door open; PC may press UP to enter/be served | OPEN2 | 1 | 0 | (via NPC_update_2) |
| **112** | door art → OPEN1 (begin closing) | **OPEN1** | 1 | 0 | :85-87 |
| **126** | door art → CLOSE; then `counter = 128`, `timer_a1 = 255`, `pc_can_enter = 0`, **`open = 0`**; `exit` | **CLOSE** | **0** | 0 | :89-92,122-132 |
| **128** | INSIDE: `timer_a1` 255→0; when 0 **and** `|pc.x−x|<96`, re-place at door (`GROUND_Y-8-hh`), door→OPEN1, `counter++` | OPEN1 | 0 | 0 | :145-169 |
| **130** | door → OPEN1 | OPEN1 | 0 | 0 | :175-178 |
| **144** | door → OPEN2 | OPEN2 | 0 | 0 | :179-181 |
| **160** | door → OPEN1 | OPEN1 | 0 | 0 | :183-185 |
| **176** | door → CLOSE | CLOSE | 0 | 0 | :187-189 |
| **177** | seed `hspd = hspd_PACE*facing_dir`; begin walking out/down | CLOSE | 0 | 0.5 | :193-196 |
| 177+ | every 16th g-frame `!(g.counter1&15)`: descend `yt += 4` toward `GROUND_Y - hh`; when reached → `counter = 0` (back to IDLE) | CLOSE | 0 | 0.5 | :197-219 |
| **0** | IDLE PACE loiter near door (±40 px, 64-f pauses) | CLOSE | 0 | 0/0.5 | :227-256 |

Timing notes `[V]`:
- Door opens over **CLOSE(1) → OPEN1(16) → OPEN2(32)** = ~31 f to fully open.
- The **served/enterable window** is `counter` 64→126 = ~**62 frames** wide;
  `open` flag is 1 for exactly that span (64 to 126, :119 vs :129).
- Step-in rise is **4 phases of `y-=4`** at counter 39/47/55/63 (the `&15==7`
  frames in 33-63) = 16 px total lift while walking in.
- Come-out re-open runs OPEN1(130)→OPEN2(144)→OPEN1(160)→CLOSE(176); the descent
  gate is the SLOW `g.counter1 & 15` global cadence, so the walk-down is gated to
  ~1 move / 16 f, not per-frame. `[V]`
- There is **NO RNG** anywhere in the ceremony body (counter −1..176). RNG
  appears only in the idle loiter (`counter==0` uses timers, not rand) — actually
  the loiter is deterministic too (`timer_a1=64` fixed). The only game-wide RNG
  touching these objects is `irandom(7)` on a "WITH BOOTS" dialogue depth quirk
  in `NPC_init2.gml:309` (unrelated to the ceremony). `[V]`

### 1.4 The SERVICE / "go inside" mechanism (`NPC_update_2.gml`)

`NPC_update_2()` is called from `NPC_4_update` during idle (`counter==0`, :254)
AND independently each frame as the button handler. It gates on
`Input.Attack_pressed || Input.Up_held` (:5), not-talking, PC in `state_NORMAL`
with no HoldItem/EnterRoom lock (:13). Then:

- **ENTER path (:22-33), NPC_4 with `pc_can_enter` (i.e. during the 64→126
  window):** if `Input.Up_held` && `gui_state == NONE` && `!pc.ogr` &&
  `pointInRect(pc.cp1X, pc.cp1Y, DoorHB_XL, DoorHB_YT, DOOR_W, DOOR_H)` →
  `gui_state = DIALOGUE2`, `dialogue_source = id`,
  **`global.pc.in_restore_house = 1`**, `pc_lock = 16777215`, `is_talking = 1`,
  `pc_can_enter = 0`. **This is "Link goes inside": press UP standing in the open
  doorway.** `[V]`
- **TALK path (:35-75):** `Input.Attack_pressed && counter==0` (idle only), the
  NPC qualifies if PC not `ogr` and `|x - DOOR_XC| >= 20` (must stand off-centre,
  not blocking the door) → `NPC_activate_dialogue()`. `[V]`

`NPC_activate_dialogue.gml`: sets `gui_state = DIALOGUE1`, `pc_lock`,
`dialogue_source = id`, forces the PC to IDLE, `is_talking = 1`, and (for NPC_4)
`timer_a1 = 6`. This is what kicks the whole ceremony: talk → 6-f greet → walk to
door. `[V]`

**What "served" DOES** (`update_Dialogue.gml`, `gui_state == DIALOGUE2`): the
service TYPE is read from the dialogue map by object-name + version:
`_TYPE = dm_dialogue[object_name + hex_str(ver) + "_Type"]`
(`update_Dialogue.gml:16-18`). The mapping (`DialogueWindow_Create.gml:45-53`):

| NPC | ver | `_Type` | effect |
|---|---|---|---|
| NPC_4 | **1** | **TYPE_HEART** | `StatRestore_timer_hp = max(get_stat_max("_Heart"),255)` → refill HP (`update_Dialogue.gml:590-595`) |
| NPC_4 | **2** | **TYPE_MAGIC** | `StatRestore_timer_mp = …` → refill MP (`:596-599`) |
| NPC_4 | **3** | **TYPE_SAVER** | `_SAVING_GAME` → `file_save(f.file_num,0)` (`:19,38-56`) |
| NPC_5 | **1** | **TYPE_QUEST** | door to the wise-man interior (routing = Exit) |

TYPE constants: `DialogueWindow_Create.gml:25-30`
(HEART=1, MAGIC=2, SAVER=3, SKILL=4, SPELL=5, QUEST=6). The heal/restore is a
gradual `StatRestore_timer` drain, not instant. `pc.in_restore_house` freezes PC
sim (`PC_update_2a.gml:1-4` early-exits the whole PC update pipeline while set;
cleared when the box closes, `update_Dialogue.gml:749`). `[V]`

### 1.5 NPC_4 vs NPC_5 — the distinction

- **NPC_4 = the SERVICE house lady** (healer/magic/save). No real exit
  (`door_exit_inst = 0`). Starts OUTSIDE, idle-pacing (`counter=0`). On talk she
  performs the full ceremony (walk to door → open → step in → 62-f served window
  → close → come back out). Service is applied when the PC presses **UP** in the
  open doorway → `in_restore_house` → `update_Dialogue` DIALOGUE2 heal/save. She
  does NOT change rooms; the "inside" is an in-place overlay. `[V]`
- **NPC_5 = the INTERIOR-door NPC** (wise-man's-daughter). Owns a real
  co-located **Exit (obj 294)** found by rect-overlap (`init2:202`). Starts
  INSIDE (`counter=128`, hidden). She only emerges (`counter==128` → 129 come-out
  cycle) once the PC is within 96 px, and only begins the exterior walk-out when
  the room's quest (`dk_spawn + "_Quest_ID"`) is complete (:20-25). Her door's
  `open` flag is toggled 1 (counter 64) / 0 (counter 126) so the Exit becomes
  passable during the served window — that Exit routes to the interior (teammate
  2's domain). The PLAYER walks through the Exit rect to enter; she is the
  animation + `open` toggle only. `[V]`

Both draw the same door art (`NPC_draw` → `NPC_draw_door`). `[V]`

### 1.6 Door ART (`NPC_draw_door.gml`) — what's actually drawn

Called every frame from `NPC_draw.gml:1`. Guards: `state` truthy, object is
NPC_4/NPC_5, and `door_draw_state != CLOSE` (so nothing draws while closed). `[V]`

```
_xl = door_draw_x - (DOOR_W>>1)   ; _yt = door_draw_y - (DOOR_H>>1)      (:11-12)
// (1) the DARK OPENING behind the leaf — sprite 525 (spr_1x1_WHT) scaled to
//     DOOR_W×DOOR_H, tinted the door's palette "B" colour:
draw_sprite_(525, 0, _xl, _yt, -1, DOOR_W, DOOR_H,
             get_pal_color(p.pal_rm_curr, DOOR_PI, "B"))                 (:13)
// (2) when OPEN1 only (half-open), the physical LEAF over the LEFT half:
if door_draw_state == OPEN1:                                            (:14)
    pal_swap_set(global.palette_image, DOOR_PI)
    draw_sprite_part(g.TownDoor1_SPR, 0, 0,0, DOOR_W>>1, DOOR_H, _xl+8, _yt)
    pal_swap_reset()                                                    (:16-18)
```
So: **OPEN1** = dark span + a half-width leaf drawn over the RIGHT half (source
`0,0,8,32` blitted at `_xl+8`), reading as a half-open door. **OPEN2** = dark
span only (leaf fully swung away → full black opening). **CLOSE** = nothing (the
room's own door tile shows through). `[V]`

**Sprite provenance (the port gap):**
- `525 = spr_1x1_WHT` (`sprites_order.txt`) — a 1×1 white pixel scaled to
  16×32; trivially reproducible. `[V]`
- **`TownDoor1_SPR` is NOT a static sprite** — `g_Create.gml:1101` sets it to 0,
  then `g_create_sprites.gml:167-204` builds it at runtime via
  `sprite_create_with_tiles` from **tileset 7, tile sources 216 & 217**, a
  2-col × 4-row block (rc offsets 00,01,10,11,20,21,30,31) = a 16×32 door leaf
  assembled from the town-door tiles. There is no `spr_TownDoor1` PNG to extract;
  to reproduce it the port must stitch tileset-7 tiles 216/217 (or author an
  equivalent 16×32 door-leaf sprite). `[V]`
- The Exit (obj 294) ALSO draws its own open-dark span (`Exit_Draw.gml:9-16`):
  when `open && is_draw_open_exit`, `draw_sprite_(525, …, ww, 32, p.C_BLK1)`.
  And its doorway sprite `Doorway1_SPR = 716 = spr_Doorway01_1` (which IS
  extracted, present in port `godot/assets/enemies/spr_Doorway01_1_0.png`). `[V]`

### 1.7 Which town NPCs are service NPCs (TownA_001 = Rauru, `rm_data_init_Town_A.gml`)

`data_spawn(list, obj, ver, x, y, …opts)`. GM Rauru is TWO screens
(`rm_num = 1`, `rm_num = 2`). Service/door spawns:

| GM src | obj | ver | x | dialogue | sprite | service |
|---|---|---|---|---|---|---|
| `:44` (rm 1) | 141 NPC_5 | 1 | 544 | DK0500 | Zoey | QUEST → Rauru spell interior (`_Quest_ID_Rauru_Spell`) |
| `:46` (rm 1) | 140 NPC_4 | 2 | 864 | DK0402 | Barb | MAGIC |
| `:80` (rm 2) | 140 NPC_4 | 1 | 208 | DK0400 | Jill | HEART (heal) |
| `:81` (rm 2) | 140 NPC_4 | 3 | 864 | DK0404 | Zoey | SAVER (save) |

Across all of Town A the ver→service pattern is consistent: **NPC_4 ver1 = heal,
ver2 = magic, ver3 = save; NPC_5 ver1 = wise-man-daughter QUEST door** (grep of
`data_spawn(rm+"_PRIO", 140/141, …)` — e.g. `:125` Ruto NPC_5, `:209` Saria
NPC_5, `:270` Mido NPC_5, `:392` Nabooru NPC_5, each with a `_Quest_ID_<town>_Spell`
opt). Sprite/dialogue = teammate 1's domain; I cite them only to pin the ver. `[V]`

---

## PART 2 — CURRENT PORT STATE + GAP ANALYSIS (`godot/scripts/npc.gd`)

The port re-implements the ceremony as a **`Cerem` enum FSM**
(`IDLE→GREET→TO_DOOR→OPENING→STEP_IN→INSIDE→COME_OUT`, npc.gd:66) driven by
`cerem_timer`, with a procedural dark-rect door (`_draw`, :309-328). It is NOT
frame-faithful. Itemised divergences (port line → correct GM value):

### G1 — service TYPE is guessed from text, `ver` is dropped `[V]`
- `main.gd:1991` `NPC.make(oname, scene, spawn_i, dialogue, sprite)` **never
  passes `ver`**, even though `spawns.json` carries it (TownA_001 shows
  `"ver":1` and `"ver":3`).
- `npc.gd:113-124` keyword-matches the dialogue text ("MAGIC"→magic,
  "RECORD/ADVENTURE/STORY/FORGET"→save, else life) to pick `house_effect`.
- **Correct:** map `ver` → TYPE directly: NPC_4 ver1=life(HEART), ver2=magic,
  ver3=save; NPC_5 ver1=QUEST (`DialogueWindow_Create.gml:45-53`). The text
  heuristic will misfire on any dialogue whose wording doesn't contain the magic
  keywords, and there's no ver-2 "magic" NPC in the port's TownA_001 sample at
  all (only ver1 + ver3), so magic houses may be mislabeled.

### G2 — phase timings are re-invented, not the GM counter boundaries `[V]`
Port `OPENING` (:227-234): `door_state=1` at `cerem_timer>=16`, `=2` at `>=32`,
then jumps to STEP_IN. GM opens at counter **16 (OPEN1) / 32 (OPEN2)** — close,
but the port has NO **counter 1 CLOSE re-assert**, no **112 OPEN1** and **126
CLOSE** closing sub-phases. Port `STEP_IN` ends at `cerem_timer>=30`; GM step-in
is counter **33–63** (31 f) with rises at the `&15==7` frames. Port `INSIDE`
uses a `<62 / ==62 / >=90` timeline; GM uses **64 (open=1, pc_can_enter=1) → 112
(OPEN1) → 126 (close, open=0) → 128 (timer_a1=255) → emerge when |pc.x−x|<96**.
Port `COME_OUT` cycles door at 16/32/48; GM cycles at **130/144/160/176** then a
`g.counter1&15`-gated descent. **Correct:** adopt the exact §1.3 table.

### G3 — walk speed / approach model is wrong `[V]`
- Port `TO_DOOR` (:218-226) walks at `PACE=8` treated as **whole px/f** via
  `step_x_44()`? — actually `hspd=(PACE*facing)&255` = 8 = 0.5 px/f (matches),
  BUT the port's approach is a **direct beeline to `door_xc`** that snaps
  `xl = door_xc-(WW>>1)` when within PACE. GM `counter==-1` paces toward the door
  and only advances when the **leading CS collision edge** enters `DoorHB`
  (`wINw`, :57) — a collision test, not a coordinate snap.
- Port has no `counter==-1` APPROACH distinct from `TO_DOOR`; GM greets 6 f
  (`timer_a1`) BEFORE turning to the door. Port `GREET` waits for the box to
  CLOSE (`not dlg_open`, :216) then heads to door — GM begins walking while the
  box is still up but `counter==-1` (the 6-f `timer_a1` is the only greet pause,
  and the walk starts the frame `timer_a1` hits 0, still mid-dialogue). **The
  port's "wait for box to close first" is a fidelity error.**

### G4 — the "go inside / served" interaction is wrong `[V]`
- Port `_service_if_entered` (:271-283): during `INSIDE`, if
  `|pc.xl-door_xc|<22` AND **U held**, calls `house_service` + shows enter_text,
  latched by `_served`.
- GM: service triggers when the PC presses **UP** with the PC's **collision
  point `cp1X/cp1Y` inside `DoorHB` (`pointInRect`)** during the `pc_can_enter`
  window (`NPC_update_2.gml:22-33`), which sets `in_restore_house=1` +
  `gui_state=DIALOGUE2`; the ACTUAL heal/save runs in `update_Dialogue`
  (StatRestore drain / file_save), gated by the dialogue state machine, with the
  PC frozen (`PC_update_2a.gml:1`). **Correct:** the trigger is a `pointInRect`
  over `DoorHB` (not a 22-px proximity), and the effect is a DIALOGUE2 handoff
  with a gradual StatRestore, not an instant `Player.hp = HP_MAX`
  (`main.gd:139-149` sets hp/mp instantly — cosmetically different from the GM
  drain animation).

### G5 — NPC_5 gating is absent / wrong `[V]`
- The prior-session note ("NPC_5 interior entry left ungated") is confirmed: the
  port treats NPC_5 like NPC_4 (`is_interior`, but the ceremony code path is
  shared and starts from `Cerem.IDLE`).
- GM NPC_5: (a) starts INSIDE (`counter=128`, `timer_a1=144`), NOT idle-pacing;
  (b) only emerges when PC within 96 px; (c) only begins the exterior walk-out
  when the town spell-quest is COMPLETE (`NPC_4_update.gml:20-25`); (d) toggles a
  REAL co-located Exit's `open` (found via `collideRect(...,294)`); (e)
  despawns/pops-inside when the PC leaves view (`in_despawn_dist`, :136-144).
  The port implements none of (a)–(e). **Correct:** NPC_5 needs the inside-start,
  the 96-px emergence, the quest gate, the Exit-`open` toggle handshake (this is
  the interface with teammate 2's Exit), and the leave-view snap-back.

### G6 — door geometry differs `[V]`
- Port `place_px` (:141-146): `door_xc = px + (WW>>1)` = xl+8 ✓ matches
  `DOOR_XC`. But `ground_y` is captured lazily on first CS-bottom contact
  (:157-160) rather than `GROUND_Y = ceil-of-256-band −24 then get_ground_y`
  (`init2:19-20`). `DoorHB_YT = (GROUND_Y+8)-DOOR_H` (16 px BELOW `DOOR_YT`) is
  not represented; the port's `_draw` dark rect is `Rect2(0, -10, ww_dark,
  HH+12)` — an eyeballed box, not the `DOOR_W×DOOR_H` sprite at `door_draw_x -
  (DOOR_W>>1), door_draw_y - (DOOR_H>>1)`.

### G7 — door ART is a flat dark rect, missing the leaf `[V]`
- Port `_draw` (:309-328): `door_state 2` → full `WW`-wide dark rect;
  `door_state 1` → left-half (`WW>>1`) dark rect; colour `Color(0.03,0.03,0.03)`.
- GM: OPEN2 = dark span (sprite 525, tinted `DOOR_PI` "B" colour, NOT pure
  black); OPEN1 = dark span PLUS the `TownDoor1_SPR` half-leaf over the right
  half. The port has **no door leaf** and the wrong half is darkened (port darks
  the LEFT half at OPEN1; GM draws the leaf over the right and darks the whole
  span behind it). Colour is also wrong (GM uses the palette-derived door colour,
  not near-black). **Quantified gap:** missing 16×32 door-leaf sprite; wrong
  tint; wrong half; no palette match to house tiles.

### G8 — NPC hidden window differs `[V]`
- Port hides the NPC only during `Cerem.INSIDE` (`_draw` :316-317).
- GM: the sprite draws normally throughout; "inside" is expressed by the NPC
  having walked UP into the doorway (the `y-=4` rises in step-in) and the door
  art covering it — the NPC isn't `can_draw_self=0`'d. The port's hard "don't
  draw" is an approximation.

### G9 — `house_effect` "magic" branch never reached in sampled data `[V]`
Because G1 drops `ver`, and TownA_001's port spawns are ver1(life)+ver3(save)
only, the keyword path defaults everything else to "life". A ver-2 MAGIC lady
elsewhere would only get "magic" if its dialogue text literally contains
"MAGIC". Fragile.

---

## PART 3 — FAITHFUL-REPLICATION PLAN (phased, NO CODE)

Marked `[V]` = grounded in GML above; `[P]` = needs a port probe to pin;
`[?]` = open question. This is a plan for the group leader / coding teammate; I
am not to code it.

### Phase A — data plumbing (unblocks everything) `[V]`
1. Thread **`ver`** from `spawns.json` through `NPC.make` (`main.gd:1991`) into
   the NPC. Replace the dialogue-keyword `house_effect` heuristic with the
   ver→TYPE table (§1.4). NPC_4: 1=life, 2=magic, 3=save. NPC_5: 1=QUEST.
2. Interface note for teammate 1: sprite/dialogue selection is theirs; I only
   need `ver` preserved. Interface note for teammate 2: NPC_5 must locate its
   co-located Exit and toggle `.open` (Phase D).

### Phase B — exact ceremony FSM timings `[V]`
3. Re-key the state machine on the GM `counter` axis (−1, 1, 16, 32, 33–63, 64,
   112, 126, 128, 129, 130, 144, 160, 176, 177+, 0) per the §1.3 table instead of
   the invented `cerem_timer` thresholds. Keep the port's readable enum names but
   drive them off `counter` so every boundary matches.
4. GREET = 6-frame `timer_a1` pause (from `NPC_activate_dialogue`), then walk
   begins WHILE the dialogue box is still up (counter −1), not after it closes.
5. APPROACH (counter −1): pace toward the door and advance to counter 1 when the
   leading CS edge enters `DoorHB` (`wINw`) — port needs a CS-edge test, it has
   `update_cs_base`; verify `csLft2X/csRgt2X` equivalents exist. `[P]`
6. STEP-IN rises: `y-=4` at counter 39/47/55/63 (the `&15==7` frames).
7. Served window `open`/`pc_can_enter` = counter 64→126 (62 f).
8. COME-OUT: door cycle 130/144/160/176; descent gated on the global
   `g.counter1 & 15` cadence (port's `Main` has a frame counter — reuse it).

### Phase C — service interaction `[V]`
9. Trigger on **UP pressed with `pointInRect(pc.cp1X,cp1Y, DoorHB)`** during the
   `pc_can_enter` window, not 22-px proximity + held-U. Set the port's equivalent
   of `in_restore_house` and hand to the dialogue system.
10. Make the heal/save a **gradual StatRestore** (drain to max) matching
    `update_Dialogue` rather than instant `hp = HP_MAX`; freeze the PC while
    restoring (GM `PC_update_2a` early-exit). This is a felt/visual fidelity item
    — confirm scope with the leader (may be acceptable as instant for now →
    `DEFERRED.md`).

### Phase D — NPC_5 gating (the interface with teammate 2) `[V]`
11. NPC_5 boots INSIDE (`counter=128`, `timer_a1=144`), hidden.
12. Locate the co-located Exit (`collideRect(BodyHB, obj 294)` equivalent — the
    port's `Exit`/`_check_exits` model; coordinate the API with teammate 2).
13. Emerge only when `|pc.x−x| < 96`; begin exterior walk-out only when the town
    spell-quest is complete; snap back inside when PC leaves view
    (`in_despawn_dist`, |x−view|>352).
14. Toggle that Exit's `open` = 1 (counter 64) / 0 (counter 126) so the interior
    becomes passable during the served window. Teammate 2 owns where it routes.

### Phase E — door ART `[V]` + `[?]`
15. Reproduce the two-layer draw: (a) sprite-525-equivalent dark span sized
    `DOOR_W×DOOR_H` at `(door_draw_x−8, door_draw_y−16)`, tinted the door's
    palette-`DOOR_PI` "B" colour (NOT near-black), for OPEN1 & OPEN2; (b) the
    `TownDoor1_SPR` **half-leaf** over the right half for OPEN1 only.
16. **Missing sprite — unavoidable deviation:** `TownDoor1_SPR` is
    runtime-assembled from **tileset 7 tiles 216/217** (2×4 block), so there is
    no PNG to extract. Options for the leader: (i) author a 16×32 door-leaf PNG
    from the town-door tiles; (ii) extract tileset-7 tiles 216/217 and stitch
    them at load (mirror `g_create_sprites.gml:167-204`); (iii) accept a
    procedural approximation and log it in `DEFERRED.md`. `[?]` which tileset
    index 7 resolves to per-scene (`dl_tileset` mapping) needs an extractor check.
17. Match the door PALETTE: port must find `DOOR_PI` via the town-door tile pair
    (216/217) behind the NPC (`init2:184-197`) so the door recolors per house.
    `[P]` verify the port's palette pipeline exposes `dg_depth_pi`.

### Phase F — verification ideas `[P]`
18. Add a `probe_services` (or extend it) case: spawn a TownA_001 NPC_4 ver1,
    force a talk, step `counter` and assert the door-state transitions at
    exactly 16/32/64/112/126 and `open`/`pc_can_enter` flip at 64/126. Derive the
    expected literals from §1.3 (per z2-analysis-toolkit's "probe literal from
    GML" recipe), don't read them from port output.
19. NPC_5 probe: assert boots at `counter=128`, emerges only when PC<96 px and
    quest complete, and toggles the co-located Exit `.open`.
20. Visual eyeball list for the user (no probe): the lady greets ~6 f, walks to
    her door at 0.5 px/f, door opens half→full, she rises into it, the opening
    stays enterable ~1 s, closes; press UP in the opening to heal/restore/save;
    she re-emerges when you approach and walks back down.

### Unavoidable deviations (for `DEFERRED.md`)
- `TownDoor1_SPR` has no static asset (runtime tile-stitch) — the leaf art will
  be an approximation unless tiles 216/217 are extracted. `[V]`
- The gradual `StatRestore` drain vs instant refill is a felt difference; may be
  deferred by leader decision. `[V]`

---

## APPENDIX — files read (all under `extracted/code/` unless noted)

`gml_Script_NPC_4_update.gml` (the ceremony), `_NPC_init2.gml` (geometry/Exit),
`_NPC_init1.gml`, `_init_vars_NPC.gml` (constants), `_NPC_draw_door.gml` (art),
`_NPC_draw.gml`, `_NPC_4_udp.gml`, `_NPC_udp_2.gml`, `_NPC_update_2.gml`
(button/enter/talk), `_NPC_activate_dialogue.gml`, `_NPC_data_init.gml`
(sprite roster), `_DialogueWindow_Create.gml` (TYPE map), `_update_Dialogue.gml`
(service effects), `_PC_update_2a.gml` (restore freeze),
`_init_mod_control_props.gml` (mod flags), `_Exit_construct.gml` /
`_Exit_Draw.gml` (obj 294 side), `_g_Create.gml` / `_g_create_sprites.gml`
(TownDoor1 assembly), `_rm_data_init_Town_A.gml` (Rauru spawns), helpers
`_wINw.gml` / `_in_despawn_dist.gml` / `_dir_to_pc.gml`.
Port: `godot/scripts/npc.gd`, `godot/scripts/main.gd`
(`_populate_spawns`/`house_service`/talk routing), `godot/data/spawns.json`.
Meta: `extracted/meta/objects_order.txt`, `sprites_order.txt`,
`scripts_index.json`.
