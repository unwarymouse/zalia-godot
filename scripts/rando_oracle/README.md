# Worlds of the original game

A seed of the original (1.7.12.0, `game/ZALiA.exe`) builds the same world in the port. The proof is
`godot/tests/rando_gm_worlds.json`, made here from the original itself, never from the port; the
checks are `seeds_` in `probe_services.gd`.

| Step | Command (Git Bash) | Result in `<save>/z2oracle` |
|---|---|---|
| Worlds | `build.sh worlds W; run.sh W S cases.txt` | `out_<name>_data/_tiles/_spoiler.txt`, `world_log.txt` |
| File starts | `build.sh starts W; run.sh W S` | `world_log.txt` |
| Dice | `build.sh dice W; run.sh W S` | `rng_out.txt` |
| Colour functions | `build.sh colours W; run.sh W S` | `world_log.txt` |
| Room and palette tables | `build.sh tables W; run.sh W S` | `dump_rm.json`, `dump_scene_palette.json`, ... |

`game/`, `tools/` and `extracted/` are not in git; in a second worktree set `Z2_ROOT` to the folder
that has them.

`cases.txt` has one world per line, `name|quest|seed as a signed 32-bit number|settings as JSON`; the
settings are the keys of `FileSelect_Rando_get_rando_settings.gml`. `cases.json` is a list of
`{name, quest, seed, settings}` of the same worlds. Put the two dumps beside the `out_*` files, then
`make_fixture.py cases.json <that folder> <starts log> <dice log> <colours log>`.

The settings screen of the original has no row for the overworld biome and scene shuffles, and the
newer source `ZALiA-src` makes extra rolls: its seeds build other worlds.
