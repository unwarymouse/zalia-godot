extends SceneTree
## Room-smoke scene lister (W1-A). Prints every scene name the real game can
## boot, one `SMOKE_SCENE <Name>` line each, from SceneLoader.list_scenes() —
## the exact list scripts/main.gd:_ready uses to resolve `--scene=<Name>`.
## Run: godot --headless --path godot -s tools/smoke_rooms.gd
##
## Why a lister and not an in-process sweep: main.gd reads its flags from
## OS.get_cmdline_user_args() once in _ready and calls get_tree().quit() when
## --frames=N runs out, and gameplay state lives in class statics (Player.*,
## SaveGame.*) that would leak from one room into the next. One room per
## process through the normal main scene is the only clean real-pipeline
## entry, so an external loop drives:
##   godot --headless --path godot -- --scene=<Name> --play --god --fly --frames=120
## and judges each run by its `QUIT frames=120 ... scene=<Name>` line (main.gd
## silently falls back to scene index 0 for an unknown name, so the scene=
## field must match). Measured ~5.6 s per room serial (663 rooms ~ 1 h).
##
## Sweep (Git Bash, from the repo root; all output in one log):
##   G=Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe; OUT="$TEMP/z2_smoke"; mkdir -p "$OUT"
##   timeout 300 $G --headless --path godot -s tools/smoke_rooms.gd 2>&1 | tr -d '\r' \
##     | sed -n 's/^SMOKE_SCENE //p' > "$OUT/scenes.txt"
##   : > "$OUT/smoke.log"; while read -r S; do { echo "=== SMOKE_BEGIN $S"
##     timeout 300 $G --headless --path godot -- --scene="$S" --play --god --fly --frames=120 </dev/null 2>&1
##     echo "=== SMOKE_END $S rc=$?"; } >> "$OUT/smoke.log"; done < "$OUT/scenes.txt"
## Judge (pass = only `SMOKE_SUMMARY scenes=<wc -l scenes.txt> failed=0`;
## an unclosed block, i.e. a killed loop, is not counted, so compare scenes=):
##   tr -d '\r' < "$OUT/smoke.log" | awk '
##     /^=== SMOKE_BEGIN /{s=$3; ok=0; err=""; next}
##     /SCRIPT ERROR|Parse Error|^ERROR:/ && !/resources still in use at exit|RID allocations .* leaked at exit|ObjectDB instances were leaked/{err=err" | "$0}
##     /^QUIT frames=120 / && index($0, " scene=" s " "){ok=1}
##     /^=== SMOKE_END /{n++; if(!ok||$4!="rc=0"||err!=""){f++; print "SMOKE_FAIL", s, $4, (ok?"":"no-QUIT"), err}}
##     END{print "SMOKE_SUMMARY scenes=" n+0 " failed=" f+0}'
##
## ===== SOAK SCENARIOS (R-G; main.gd soak hooks, inert unless the flag is
## passed; every run also fails on SCRIPT ERROR / Parse Error / ^ERROR) =====
## G=Q:/godot_v4.7/Godot_v4.7-stable_win64_console.exe, from the repo root:
##   $G --headless --path godot -- --scene=<S> --play --god <flags> --frames=<N>
## Adding `--fixed-fps 60` before the `--` gives the same log several times
## faster (no wall-clock pacing; the game steps on frames, not time).
## BOSS KILL  --walk=<L|R toward arena_x> --killboss=500 --frames=1500
##   (PalcE_018 needs --quest2; the bosses listed below have their own line). One lethal GameObj.damage_gob hit. Pass lines,
##   in order: BOSS_SEAL ... | SOAK_KILLBOSS <Class> hp=N -> 0 killed=true
##   seal_st=3 | SOAK_BOSS dying | SOAK_BOSS gone | SOAK_GATE sub_states=[5,5,]
##   (DSTR; the gate explodes in GameObjectB state EXPLODE, sub_state stays 5)
##   | SOAK_PCLOCK on | [] | SOAK_EASE start dur=.. | SOAK_EASE end t=.. dur=..
##   | SOAK_PCLOCK off. Add --levelup=auto (Enter confirms the level-up menu).
##   Mounted Rebonack: SOAK_FIGHT ... dismounted=true then RebonackKnight
##   killed=true. ShadowLonk/Barba/Ganon1-3 have inline sword code (no
##   callable entry): "via input fight" drives the real input path.
##   Bosses that need their own flags:
##   Carock  --scene=PalcD_025 --play --god --spawncell=49,20 --killboss=500
##           --frames=1500  (no --walk: with --walk=L Link falls into the lava)
##   Thunderbird  --scene=PalcG_021 --play --god --spawncell=48,14
##           --killboss=700 --frames=3200
##   ShadowLonk  --scene=PalcG_064 --play --god --spawncell=63,54
##           --killboss=400 --frames=24000
##   Barba   --scene=PalcF_033 --play --god --spawncell=39,10 --atklevel=8
##           --killboss=30 --levelup=auto --frames=6000  (seal f91, dies
##           f2100-f3800 by seed; run it with --rngseed=1, 2 and 3). A PC
##           death restarts the fight in the rebuilt room: SOAK_REARM
##   Ganon1  --scene=PalcH_064 --play --god --quest2 --items=2097152
##           --setquest=_Bottle01_State --castspell=256 --killboss=60
##           --frames=8000  (floor_hp -> [0,0,0], FALL, TRAVEL -> PalcH_032;
##           the fight re-arms 60f into each later boss room). To start in the
##           corridor instead, add --spawncell=3,54
##   Ganon2  --scene=PalcH_032 --play --god --quest2 --spawncell=113,50
##           --walk=R --killboss=60 --frames=20000 (deterministic: hp 0 at
##           f15612, then TRAVEL -> PalcH_033 cameo -> PalcH_255). The driver
##           only stand-stabs slot 3; slots 1/2 need the stab-block stairs,
##           so under --god he walks off the left edge (GM has no x bound,
##           update_battle:5-17) and the kill lands off-room (see DEFERRED)
##   Ganon3  --scene=PalcH_255 --play --god --quest2 --killboss=60 --g3align
##           --frames=160000 (3 skull pools empty, killed at about f124800,
##           TRAVEL WestA_059 via _WestA_3B00, CutsceneGameEnd1B).
##           Whole chain: the Ganon1 line + --walk=R --g3align; not re-run at
##           that length.
##   Tools: --rngseed=N (GmEngineRng.set_seed(N) once the boot scene is up,
##   prints SOAK_RNGSEED N: another boss script per seed, the same one per rerun),
##   --atklevel=N (f.level_atk), --setquest=KEY, --dumpcols (floor
##   rows per column at frame 1), --dumpcol=F,R0 (PC column solids every 60f),
##   --dumprow=R (row R solid + liquid + the GM view at frame 1), --g3align.
## DIALOGUE  --talk=<frame>[,<NPC_obj>]  walks to the nearest (or named) NPC,
##   greets via the real Attack dispatch (waits while another NPC is first in
##   range), advances each fully typed page. Pass: SOAK_DIALOGUE target ->
##   open speaker=<obj@x> -> char36 -> close. Door NPCs then walk to door_xc
##   and hold UP: second open/close; heal/magic: SOAK_REFILL lines AFTER the
##   serve page's char36 (rooms: TownA_000 --talk=40,NPC_1 townsperson;
##   TownA_000 --talk=40,NPC_4 --castspell=1 magic house; TownA_096
##   --talk=40,NPC_7 spell-giver: close ... spells_learned=1 (was 0)).
## CRYSTAL   --placecrystal (holders spawn seated: SaveGame.mark_consumed)
##   PalcA_012 --placecrystal --spawncell=70,21 --inputscript=<hop-right>
##   Pass: SOAK_CRYSTAL preplaced | st=3 y=176/176 pc_lock=false hidden=false
##   and no later st change while Link walks past the holder.
## ELEVATOR  EastA_021 --spawncell=29,20 --inputscript=<"0,1" / "22,4">
##   --frames=900. Pass: TRAVEL EastA_021 -> EastA_142 via _EastA_5A80.
## THUNDER   --castspell=<bit> (frame 30 refills MP then casts). Pass: SOAK_CAST.

var _done := false


func _initialize() -> void:
	var names := SceneLoader.list_scenes()
	for n in names:
		print("SMOKE_SCENE ", n)
	print("SMOKE_SCENES count=%d" % names.size())
	_done = true
	quit(0 if names.size() > 0 else 1)


## Watchdog: if _initialize aborted on a runtime error, exit non-zero on the
## first frame instead of idling forever.
func _process(_delta: float) -> bool:
	if not _done:
		_done = true
		print("SMOKE_SCENES aborted (runtime error inside the lister)")
		quit(1)
	return false
