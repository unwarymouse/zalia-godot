# Session-40j digest (#203 close-out + 40g-40i riders, 2026-07-19 ~00:00)

**NEW LANE THIS SESSION**: the godot-ai MCP's rich tools (game_eval /
take_screenshot) were NOT registered in this Claude session — but a
WINDOWED game launched from the shell renders fine on the desktop, so
the whole digest ran via `--shot=` flag captures + a Python input
driver (scratchpad drive_digest.py: scancode keybd_event + DPI-aware
window-rect ImageGrab). **This supersedes the DEFERRED :705 "windowed
screenshots don't work" note.** Every shot below = the real game
framebuffer. Interactive menu navigation is workable but focus-fragile
(one run lost foreground mid-script — stopped rather than spray keys).

## #203 digest checklist

| check | result |
|---|---|
| pause hold-F3 FOUND-HINTS panel | ✔ `11_pause_hints_777.png` — "--- HINTS --- / NO HINTS FOUND YET!" on a fresh 777 file (correct empty state) |
| pause hold-F4 KEYS panel | ✔ `12_pause_keys_777.png` — P1-P6 key-sanity rows 0/3, 0/4, 0/4, 0/6, 0/5, 0/6 (seed-777 randomized key requirements) |
| jittered-stat live spot | ✔ `10_pause_map_777.png` — the pause SPELL panel header reads **MAGIC...048** = the randomized spell cost live in-game |
| '?' hint NPC | ✔ `10_pause_map_777.png` right edge — a townsfolk with the '?' bubble walking Mido under 777 (the R6b hint-NPC art) |
| hint dialogue / SORRY | ✔ **captured session 40r** (notes/digest_40r/ 12/13 — "THE CANDLE IS IN A CAVE." + the _Rauru "SORRY, NOTHING.") |
| recoloured dungeon A/B | ✔ `06_palace_vanilla.png` vs `07_palace_seed777.png` — PalcA_016 gray stone → green ts_DungeonF01/Alt01 reskin + recolored/swapped enemies (log: 2 `RANDO tileset swap` lines) |
| recoloured/shuffled town | ✔ `08_town_seed777.png` — TownA_066 renders TownA_086's street (log `RANDO town street _TownA_46: TownA_066 -> TownA_086`) w/ palette shift |
| FileSelect rando editor | ✔ **interior fully filmed session 40r** (notes/digest_40r/ 01-10 — every page incl. the two 40n rows OFF→ON) |
| rando tunic tiers | ✔ **pixel-proven session 40r** (notes/digest_40r/ 14-16 — #A40000→#8000F0→#183C5C via SHIELD/RING, == _Palette_PC01 tiers; ~~level-gated~~ the tiers are spell/ring-gated, not level-gated) |
| zero errors | ✔ all runs clean (0 SCRIPT ERROR) |

## 40g-40i riders (eyeball-list items self-verified)

- ✔ **40i fast-travel torch + open doorway** — `test shot/10`: Mido's
  white house shows the black OPEN doorway + the lit marker torch.
- ✔ **40i Rauru street** — `02` (torch off-frame; the open-hole art
  visible; BGR4 confirmation rides the ft_ pins).
- ✔ **40i drip overdraw** — `03` MazIs_077 (authored pillar-stub art
  w/ a drip mid-fall + a converted Bot), `04` EastA_135 (the fallback
  $E0E5F1F1 patch at the ceiling + multiple converted Bots).
- ✔ **40i MazIs doorway sprites** — `05` PalcZ_009 (_MazIs_B8's two
  door_id-0 doorways in the wall band).
- ✔ **40h S6b scene swap LIVE** — `09`: room `_PalcA_10` under
  `--rando-gen=777 --rando-scenes` renders PalcG_005's blue-checkered
  geometry (log `RANDO scene _PalcA_10 uses _PalcG_8 (PalcG_005)`).
- ✔ **Quest-2 wake-Zelda greet** (accidental capture, `17`/`30`) —
  awake ver-2 Zelda at North Castle, typewriter mid-reveal ("TAKE THIS
  AND DEFEAT DA") then the full page. BUT SEE THE ANOMALY BELOW.
- ✔ **Quest-1 Zelda asleep vanilla** — `40_zelda_vanilla_check.png`
  (debug `--scene` lane correct).

## ⚠ DEFECT CANDIDATE — **ROOT-CAUSED + FIXED session 40t (task #230)**

**Resolution**: the mechanism was `SaveGame.load_save()` unconditionally
loading any on-disk `save_<n>_Rando_Data.txt` — including for an UNCREATED
slot, a slot/sidecar pairing GM cannot produce (register_file:142-147 is
the only GM sidecar writer and FileSelect_Main_update:26-37 resets every
rando table to defaults before file_load). With the --rando-gen debug
lane's seed-777 sidecars on disk, starting the uncreated slot booted a
fully-shuffled "new game" — the structural town/palace relocations
misread as "quest-2 state" at 1 AM (`quest_num` provably stays 1 on that
path; the ver-2 Zelda gate reads SaveGame.quest_num, which no lane sets
to 2 without --quest2/rollover/save-data). FIX: load_save now clears the
overlay for save_created=0 slots (RandoData.debug_file keeps its
override). 5 dc_ probe_ui pins; original filing kept below for the
record.

*(original filing, superseded:)*

**A FileSelect-started file on slot 1 booted into the QUEST-2 North
Castle state (awake ver-2 Zelda + the 0Z_01_ greet) when seed-777
sidecars were on disk for the slot** — the file was UNCREATED
(`{"save_created":0}`), the name was not "ZELDA", and quest_num should
be 1. The vanilla `--scene=WestA_000 --play` lane is CORRECT (Zelda
asleep). Repro recipe: `--rando-gen=777` once (writes slot-1 sidecars),
then boot `--title`, register/start slot 1 via FileSelect → observe.
Suspects: the FileSelect start lane reading the overlay's merged
`_Quest02_*` rows (scene_loader:55-61 counts an overlay-only Quest02
row as quest-2 data — maybe a sibling lane flips more than the tile
file), or spawn_quest_ok resolution on the fsel-run path. NOT
user-save-corrupting (slot files verified stubs; old save.json
untouched).

## Hygiene

- Slot-1 rando sidecars (my `--rando-gen=777` artifacts) deleted from
  user://; save_1/save_3.json = pre-existing uncreated stubs; the old
  save.json (Jul 10) untouched.
- Failed-navigation captures pruned; 18 evidence shots kept here.
- No stray Godot processes (all runs were owned child processes).
