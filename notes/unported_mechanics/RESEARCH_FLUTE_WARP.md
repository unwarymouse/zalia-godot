# RESEARCH: FLUTE (whistle) overworld use — plain flute + Tornado01 warp

**Status:** research only, nothing coded. All citations are `ZALiA-src\scripts\*.gml`
(official GM source) cross-checked against `extracted\code\gml_Script_*.gml`
(identical build). Line numbers are from the ZALiA-src copies.

## Size estimate: **M** (with a big caveat)

The flute has **two** behaviors and they split cleanly by scope:

- **Plain flute (PORTABLE, ~S–M):** Attack button on the overworld → plays the
  flute tune → at the end of the tune it (a) **banishes a River Devil** on the
  faced tile and (b) **reveals the Three-Eye-Rock palace** two tiles south. No
  Tornado01 sprite is involved. This is the part worth porting.
- **Tornado01 warp (OUT OF SCOPE, do not port):** the spinning-tornado
  town-to-town warp is a **randomizer** feature. It is gated on
  `g.Rando_FLUTE_WARPING` **and** `Input.Magic_held` **and** an active
  randomizer save-file setting. Randomizer is OUT per `DEFERRED.md`. **The
  deferred "Tornado01 warp animation" belongs entirely to this out-of-scope
  path.** So the sprite-art deferral is correctly deferred; the *portable*
  flute mechanic (river devil / palace reveal) does not use Tornado01 at all.

Net: if we implement the flute, we implement the plain-flute effects and can
leave Tornado01 unported without losing any in-scope behavior.

---

## 1. GML GROUND TRUTH

### 1.1 Item bit
`ZALiA.project.gmx:16157-16161` (extracted mirror `extracted\code` constants):
```
ITM_CAND = $0001
ITM_GLOV = (ITM_CAND <<1)   ; $0002
ITM_RAFT = (ITM_GLOV <<1)   ; $0004
ITM_BOOT = (ITM_RAFT <<1)   ; $0008
ITM_FLUT = (ITM_BOOT <<1)   ; $0010  = 16
```
Port already has this: `godot\data\items.json` → `"ItmA4": {"bit": 16, "hold":
1, "sprite":"spr_Item_Flute", "type":"_FLUTE"}`. Registered in
`g_Create.gml:2572-2583` (object `ItmA4`, type `STR_FLUTE`, is a hold-item).
`Player.items & 0x10` is the have-flute test.

### 1.2 Input / menu path that triggers it
**The flute is NOT used from the pause menu.** It is the **Attack button pressed
on the overworld**. `Overworld_Step.gml`:

```
117  if(!dest_dist && Input.pressedC)          // 'a' or 'b' pressed, and standing still
120      if (Input.Jump_pressed)  { ... HAMMER ... }   // Jump = hammer
271      else if (Input.Attack_pressed)                 // Attack = flute
273          if (f.items&ITM_FLUT)
```
Restrictions on the *press* itself: `!dest_dist` (must be standing still, not
mid-step). No biome restriction. Direction matters only for the river-devil
target (see 1.4). `pressedC` = A or B pressed; `Jump_pressed` routes to hammer,
`Attack_pressed` routes to flute (`Overworld_Step.gml:118,120,271`).

### 1.3 The two branches (`Overworld_Step.gml:273-336`)
```
273  if (f.items&ITM_FLUT) {
275      var _warp_qualified = false;
277      if (g.Rando_FLUTE_WARPING
278      &&  Input.Magic_held
280      &&  val(f.dm_quests[?STR_Warp+STR_Qualified]) ) {      // some town opened
282          if ( <any of Randomize_Item/Spell/Dungeon/Town _Locations save settings> )
287              _warp_qualified = true;
288      }
292      if (_warp_qualified) { ...WARP state machine...  }     // §2 — randomizer only
325      else {
327          if (_C1 && !Warp_is_warping) {                     // _C1 = !dest_dist && !exit_owrc && !flute_timer
330              var _INST = aud_play_sound(get_audio_theme_track(STR_Flute));
332              flute_timer = round(audio_sound_length(_INST)*room_speed) + 8;
333          }
334      }
335  }
```
- `g.Rando_FLUTE_WARPING = true` by default (`g_Create.gml:498`), **but** the
  warp still needs `Input.Magic_held` held during the press AND a randomizer
  save-file setting on (`global.dm_save_file_settings[?STR_Randomize+...]`).
- With randomizer OFF (our target), `_warp_qualified` is always false → the
  **plain flute** path runs: play `STR_Flute` theme, set
  `flute_timer = round(sound_length*60) + 8`.
  - `Overworld_Create.gml:217` keeps a fallback constant
    `FLUTE_DURATION1 = $88 + $8` (= 144) noted as "at worst, an approximation"
    but the live code uses the measured audio length, not this constant.

### 1.4 Plain-flute EFFECTS at end of tune (`Overworld_Step.gml:503-575`)
Each frame `flute_timer--`; when it hits 0 (and `Warp_state != Warp_state_FLUTE`,
i.e. this was the non-warp flute):

**(a) River Devil banish** (the *faced* tile, `pc_dir`):
```
514  _ow_clm = _pc_clm + _PC_DIR_SIGN_X;   _ow_row = _pc_row + _PC_DIR_SIGN_Y;
516  _owrc   = (_ow_row<<8) | _ow_clm;
520  if (val(dm[?hex_str(_owrc)+STR_River_Devil+STR_State])) {
522      dm[?..River_Devil_State] = 0;
523      aud_play_sound(get_audio_theme_track(dk_Fanfare), ...);
527      _tsrc = val(dm[?..STR_TSRC+STR_Under+STR_River_Devil], -1);
528      if (_tsrc==-1) switch(val(dm[?..River_Devil])) {
531          default: _tsrc = (TILESET1_TS_IDX<<8)|TSRC_PATH02;     // path
532          case 1:  _tsrc = (TILESET1_TS_IDX<<8)|TSRC_BRDG1B;     // $B3 vertical bridge
533      }
537      Overworld_tile_change_1a(_rm_clm,_rm_row, _ow_clm,_ow_row, _tsrc);
538  }
```
So the River Devil tile in front of Link is cleared and replaced with a path (or
a **bridge**, `TSRC_BRDG1B $B3`, if `River_Devil==1`), with a fanfare. This is
ZALiA's "banish the River Devil / bridge the river" — it does *not* enter a
side-scroll fight; the flute alone removes it on the overworld.

**(b) Three-Eye-Rock palace reveal** (else branch, fixed **two tiles south**):
```
549  _ow_clm = _pc_clm;   _ow_row = _pc_row + 2;
551  _owrc   = (_ow_row<<8) | _ow_clm;
553  if (_owrc==val(dm[?MK_OWRC_PAL_THRE1]) && !val(dm[?..STR_Open])) {
556      aud_play_sound(get_audio_theme_track(dk_Fanfare), ...);
558      dm[?..STR_Open] = 1;
562      _tsrc = (TILESET1_TS_IDX<<8)|(TSRC_PALA02+1);   // palace w/ biome bg
564      Overworld_tile_change_1a(...);
565  }
```
Reveals the hidden Three-Eye-Rock palace 2 cells below Link (the classic
"play the flute at the rock to reveal the palace"), fanfare + tile→palace, and
marks it open so its exit becomes enterable.

Only one of (a)/(b) fires per flute (river-devil is checked first; palace is the
`else`). Both are **randomizer-independent** — available in a normal playthrough.

### 1.5 What blocks movement while the flute plays
`Overworld_Step.gml:10` `_C1 = !dest_dist && !exit_owrc && !flute_timer` gates
the movement/attack block, and `:348 if(!flute_timer)` gates PC sprite-index
update — so while `flute_timer>0` Link is frozen and cannot walk or re-trigger.

---

## 2. Tornado01 OBJECT / WARP (out of scope — documented for completeness)

**Not an object.** `spr_Tornado01` is a **sprite drawn by the overworld
controller**, not a GM object instance. `objects_order.txt` has no Tornado
object; the warp is a **state machine of variables on the OVERWORLD
controller**, and the sprite is blitted in the draw step.

- Sprite: `spr_Tornado01.sprite.gmx` — 16×16, single frame
  (`images\spr_Tornado01_0.png`), origin (8,8), bbox (0,1)-(14,14). Animation is
  fake: the controller flips `Warp_xscale` between +1/-1 on a timer to make it
  "spin", and cycles the palette index. It has no walk frames.

### 2.1 Warp state constants (`Overworld_Create.gml:806-843`)
```
Warp_state_FLUTE=1, _SPIN_UP=2, _VANISH=3, _OWRC_CHANGE=4, _APPEAR=5, _SPIN_DOWN=6
Warp_FLUTE_THEME = STR_Warp+STR_Flute            ; "_Warp_Flute" audio theme
Warp_DURATION1=$70, Warp_DURATION2=$40, Warp_DURATION3=$30
Warp_destination_num=1
```

### 2.2 Warp state machine (`Overworld_Step.gml:586-675`)
`Warp_timer` counts down each frame; on 0 the state advances:
- `FLUTE` (timer = flute audio length) → set timer `$40`, go `SPIN_UP`.
- `SPIN_UP` (`$40`, cancel window: moving off `Warp_owrc` cancels) → if still on
  `Warp_owrc` and `!exit_owrc`, `Warp_is_warping=true`; timer `$30`, go `VANISH`.
- `VANISH` (`$30`) → if warping, timer `$20`, go `OWRC_CHANGE`; else reset.
- `OWRC_CHANGE` (`$20`, screen cleared to `p.C_BLK1`) → `pcrc =
  Warp_dg_DESTINATIONS[#idx,1]`; refresh tiles at the new town; reset encounters
  / BAIT; timer `$30`, go `APPEAR`.
- `APPEAR` (`$30`) → timer `$70`, go `SPIN_DOWN`.
- `SPIN_DOWN` (`$70`) → reset, `Warp_state=0`.

### 2.3 Destination table (`Overworld_Create.gml:843-917`) — **the warp table**
`Warp_dg_DESTINATIONS` grid, 3 rows per column: `[0]=STR name key, [1]=OWRC
spawn cell, [2]=display label`. Ten towns:
```
Rauru      g.OWRC_TOWN_RAUR1  "RAURU WOODS"
Ruto       g.OWRC_TOWN_RUTO1  "RUTO MOUNTAINS"
Saria      g.OWRC_TOWN_SARI1  "SARIA RIVER"
Mido       g.OWRC_TOWN_MIDO1  "MIDO HARBOR"
Nabooru    g.OWRC_TOWN_NABO1  "NABOORU FIELD"
Darunia    g.OWRC_TOWN_DARU1  "DARUNIA MOUNTAINS"
New Kasuto g.OWRC_TOWN_NEWK1  "HIDDEN TOWN"
Old Kasuto g.OWRC_TOWN_OLDK1  "KASUTO RIVER"
Bulblin    g.OWRC_TOWN_BULB1  "DRAGMIRE TOWN"
```
`OWRC_TOWN_*` are resolved at init from the OW data map keys
(`Overworld_init_data.gml:41-57`, e.g. `OWRC_TOWN_RAUR1 =
val(other.dm[?MK_OWRC_TWN_RAUR1], _DEFAULT)`). Cycling destinations: each Attack
press while in `FLUTE`/`SPIN_UP` advances `Warp_destination_num` to the next
town whose `f.dm_quests[?STR_Warp+STR_Qualified<name>]` is set
(`Overworld_Step.gml:310-321`). A town becomes qualified the first time you
enter it (`g_Room_Start.gml:162-164`).

### 2.4 Draw (Tornado spin + label)
`Overworld_udp.gml:80-189` builds the draw state:
- `FLUTE`: `Warp_sprite=spr_Tornado01` on odd `flute_timer`, `Warp_xscale` from
  `flute_timer&$10` (`:91-97`).
- `SPIN_UP`/`SPIN_DOWN`: `spr_Tornado01`, `Warp_xscale` bit chosen by timer
  windows (`:100-143`) for the accelerating/decelerating spin.
- `VANISH`/`APPEAR`: switches to `spr_pop01_1/2/3` puff sprites (`:178-187`).
- Palette cycles `p.dg_PI_SEQ[#0,(Warp_timer>>2)&$3] + p.PI_LIT1` (`:165`).
- `WarpText` (destination label) drawn above the tornado during `FLUTE`/`SPIN_UP`
  (`:167-176`), text = `Warp_dg_DESTINATIONS[#num-1,2]`.
Final blit: `Overworld_Draw.gml:273-282`
(`draw_sprite_(Warp_sprite,0, Warp_draw_x,Warp_draw_y, Warp_pi,
Warp_xscale,Warp_yscale)` + `draw_text_` for the label).

---

## 3. Vanilla-Zelda-II assumptions CHECKED

- **Banish River Devil:** YES, but overworld-only — flute clears the faced
  River-Devil tile to a path/bridge (`Overworld_Step.gml:520-537`). No fight.
- **Reveal hidden palace:** YES — Three-Eye-Rock palace 2 cells south
  (`:553-564`). This is ZALiA's hidden-thing reveal.
- **Flute affects side-scroll enemies/bosses:** **NO.** Grep of the entire
  ZALiA-src for `flute|whistle|Tornado` hits only overworld scripts, the sound/
  sprite assets, `g_Step.gml:128` (`!global.OVERWORLD.flute_timer` — a pause/
  audio gate, not an enemy reaction), `Item_init.gml` (pickup comment),
  `aud_play_combo1.gml:26` (the flute SFX combo), and `Audio_Create.gml` (theme
  registration). **No enemy/boss reacts to the flute.** (Point 4: nothing to
  port.)
- **Warp = town-to-town only** (no palace/dungeon warp), and randomizer-gated.

---

## 4. DATA REALITY (extracted vs missing)

The overworld `dm` map is built from Included File `other/OverworldData01.txt`
(`OVERWORLD_INIT_METHOD=3`, `Overworld_Create.gml:32`) parsed by
`Overworld_init_data_1.gml`. The flute-relevant data authored there / in
`g_Room_Start.gml`:

| Datum | GML author | In port data? |
|---|---|---|
| River-Devil tiles + under-tsrc | `Overworld_init_data_1.gml:877-879` ("Monster" object layer → `dm[owrc+_TSRC_Under_River_Devil]`); state set 1 in `g_Room_Start.gml:645-666` | **NO** |
| River-Devil banish tsrc (PATH02 / BRDG1B $B3) | `Overworld_Step.gml:527-533` (literals) | derivable from constants, not data |
| Three-Eye-Rock palace OWRC | map key `MK_OWRC_PAL_THRE1` in the OW data txt (`Overworld_Step.gml:553`, `Overworld_init_data.gml:57`) | **NO** |
| Town warp-spawn OWRCs `OWRC_TOWN_*` | map keys `MK_OWRC_TWN_*` (`Overworld_init_data.gml:41-57`) | **NO** (warp OOS anyway) |
| Warp destination table + labels | `Overworld_Create.gml:843-917` (hard-coded in GML, not the txt) | **NO** (warp OOS) |

Port extractor coverage: `godot\data\ow_world.json` is produced by
`scripts\extract_ow_world.py`, which reads **only `_Exit_*` Tiled objects**
(room entrances). It does **not** read the "Monster" (River Devil) layer, the
`MK_OWRC_PAL_THRE1` map key, or the `MK_OWRC_TWN_*` keys. So the plain-flute
data (River-Devil cells + Three-Eye-Rock OWRC + their under-tiles) needs a
**new extractor slice** over `OverworldData01.txt` — likely a small addition to
`extract_ow_world.py` (or a sibling `extract_ow_flute.py`) that walks the same
Tiled JSON for the Monster object layer and those map keys. The **GML author to
mirror is `Overworld_init_data_1.gml`** (tile/object layer walk) plus the
map-key reads in `Overworld_init_data.gml:41-57`. `ow_world.json` cell records
already carry `open` flags, so the "mark palace open" write has a home.

---

## 5. PORT INTEGRATION SKETCH

Current port OW state (all in `godot\scripts\`):
- `ow_player.gd tick()` (`:81-114`) is **movement-only**: reads held direction,
  steps 1px/frame toward the target cell, swamp = every-other-frame. It reads
  **no Attack/B button** and has **no item-use path**.
- `main.gd _tick_overworld()` (`:670-692`): polls input, rides rafts
  (`_raft_ride`), ticks `ow_player`, ticks OW monsters, checks exits, moves cam.
  **No flute, no hammer, no River Devil, no palace reveal.**
- `main.gd:757` uses `GameInput.attack_pressed`, but only inside
  **side-scroll** (`_tick_side_scroll`), for NPC-talk. On the overworld the
  Attack button is currently unread → **the item-USE action does not exist yet
  on the overworld. This is the precise gap.**
- Pause menu (`godot\ui\pause_menu.gd`) ITEM tab is a **passive inventory
  display** (`_draw_item_tab`, `:284-285`); it does not "use" items, matching GM
  (the flute is never used from the menu). So no pause-menu change is needed.

Proposed hooks (plain flute only):
1. **Input:** in `_tick_overworld()` (or a new `OwPlayer` sub-mode), add the GM
   gate: `if not ow_player.moving and GameInput.attack_pressed and (Player.items
   & 0x10):` → start the flute. Mirror `Overworld_Step.gml:117-121,271-273`
   (Attack, not Jump; standing still).
2. **New state:** a `flute_timer` on the OW controller (or an `OwFlute` helper
   class, e.g. `godot\scripts\ow_flute.gd`), counting down
   `round(sound_length*60)+8` frames, freezing `ow_player` movement while > 0
   (mirror `_C1` gating). Play the `_Flute` audio theme via the existing audio
   service.
3. **On expiry:** replicate `Overworld_Step.gml:503-575`:
   - faced cell (`ow_player.cell()` + facing) → if it's a River-Devil cell
     (from new data), swap its tsrc to path/bridge, play fanfare, clear the
     River-Devil flag.
   - else cell 2 rows south == Three-Eye-Rock OWRC and not open → swap to palace
     tsrc, play fanfare, set `open`.
   Both need `TileWorld`/`ow_map` tile-mutation + a redraw refresh.
4. **New data:** `ow_flute.json` (or added keys in `ow_world.json`) with the
   River-Devil cell list + under-tsrc and the Three-Eye-Rock OWRC, produced by
   the new extractor slice (§4).
5. **Tornado01 warp:** leave unported. It is randomizer-only; document in
   `DEFERRED.md` that `spr_Tornado01` + `Warp_*` state machine are OOS with the
   randomizer, and that the plain flute does not use them.

Suggested new class names: `OwFlute` (`godot\scripts\ow_flute.gd`) owning
`flute_timer` + the two end-of-tune effects; extractor `extract_ow_flute.py`
(or extend `extract_ow_world.py`).

---

## 6. PROPOSED PROBE PINS (plain flute)

All numbers GML-derived; cite in the probe:

- **Item bit:** `Player.items & 0x10` gates the flute
  (`ZALiA.project.gmx:16161`, `items.json` ItmA4 bit 16).
- **Trigger gate:** flute starts only when standing still + Attack pressed;
  Jump→hammer, Attack→flute (`Overworld_Step.gml:117-120,271-273`). Probe: with
  flute owned, `attack_pressed` while `!moving` starts `flute_timer`; while
  `moving` (mid-step) it must NOT.
- **flute_timer formula:** `round(audio_sound_length(_Flute)*60) + 8`
  (`Overworld_Step.gml:332`), fallback constant `FLUTE_DURATION1 = $88+$8 = 144`
  (`Overworld_Create.gml:217`). Pin the `+8` and the frozen-while-nonzero
  invariant (`Overworld_Step.gml:10,348`).
- **River-Devil banish target = faced tile:** replaced tsrc = `TSRC_PATH02`
  (default) or `TSRC_BRDG1B` = **$B3** when `River_Devil==1`
  (`Overworld_Step.gml:527-533`); fires `dk_Fanfare`.
- **Three-Eye-Rock reveal = 2 tiles south:** `_ow_row = _pc_row + 2`, only if
  `owrc == MK_OWRC_PAL_THRE1 && !Open`; sets `Open=1`, tsrc `TSRC_PALA02+1`,
  `dk_Fanfare` (`Overworld_Step.gml:549-564`).
- **Only one effect per flute** (river-devil first, palace `else`); flute is a
  no-op if neither target present.
- **No side-scroll flute effect** — assert no enemy reads the flute (negative
  pin, §3).

If the warp is ever revisited (randomizer in scope): pin `Warp_DURATION1/2/3 =
$70/$40/$30`, states 1..6, destination table order (§2.3), cancel-by-moving in
`SPIN_UP`, `Input.Magic_held` requirement.

---

## 7. OPEN QUESTIONS / FILES NEEDED BY EXACT NAME

- **`other/OverworldData01.txt`** (GM Included File) — the source of `dm` /
  River-Devil "Monster" layer / `MK_OWRC_PAL_THRE1`. **Not yet located in this
  repo tree** (it is a GM included file, likely under `ZALiA-src\datafiles\` or
  embedded in `data.win`). Needed to write the new extractor slice. If absent
  from both `ZALiA-src` and `extracted\`, **STOP and name it** before coding the
  extractor.
- **`MK_OWRC_PAL_THRE1` / `MK_OWRC_TWN_*` macro definitions** — referenced by
  `Overworld_init_data.gml:41-57` and `Overworld_Step.gml:553` but their `MK_*`
  string-key macro definitions were not located in `g_Create.gml` (grep
  returned nothing). Need the file that defines the `MK_OWRC_*` macros to map
  keys → the txt data (check `ZALiA.project.gmx` constants block near line
  16150+, or a `_Create`/macro script). Named here for follow-up.
- **`River_Devil` count/index list** — `g_Room_Start.gml:645`
  `dm[?STR_OWRC+STR_River_Devil+hex_str(_i)]` implies an indexed list of
  River-Devil OWRCs; confirm how many and where authored
  (`Overworld_init_data_1.gml` Monster layer) when building the extractor.
- **Randomizer/warp = OUT** per `DEFERRED.md` — no action; recorded so the
  Tornado01 art deferral is understood as correct.

---

## 8. LEADER VERIFICATION ADDENDUM (2026-07-09, session 27)

The two §7 STOP-and-name items are RESOLVED:

- **`OverworldData01.txt` FOUND** at `game\ow_tile_data\OverworldData01.txt`
  and `ZALiA-src\datafiles\ow_tile_data\OverworldData01.txt` (identical GM
  included file). The extractor slice has its input.
- **`MK_OWRC_*` macros FOUND**: they are project-level constants in
  `ZALiA-src\ZALiA.project.gmx` (constants block; e.g. line 16847:
  `MK_OWRC_PAL_THRE1 = (STR_OWRC + STR_Three_Eye_Rock_Palace + "01")`).
  Not in g_Create.gml — grep the .gmx `<constant name="MK_OWRC_` block for
  the full key set when writing the extractor.

Remaining open item: the River_Devil indexed-list count (§7 third bullet) —
resolve while writing the extractor by reading `Overworld_init_data_1.gml`
against the located txt.
