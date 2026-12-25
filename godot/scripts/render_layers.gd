class_name RenderLayers
## The single GM-depth -> Godot z_index table (PORT_CONTRACT.md §5).
##
## GM draws HIGHER `depth` further BACK; Godot draws HIGHER `z_index` in FRONT,
## so the mapping is order-reversing: for any two layers here,
## GM depth a < depth b  <=>  z(a) > z(b) (or equal z resolved by tree order,
## where noted). New z values belong in this table, keyed by their GM depth;
## an object's factory-set z is authoritative (no blanket z after construction).
##
## Tile layers are built by scene_loader.gd / tile_world.gd; their bands are
## mirrored here (not owned) so sprite layers can be placed against them.

# --- GM depths (the source column; probe_services pins the ordering) ---------
const GM_GOB := -26             # GameObjectB_init.gml:9-12 (ancestor 24 Enemy; others -16)
const GM_GOB2 := -16            # GameObjectB_init.gml:13-16 non-Enemy GOB (SpTrC 208, FiRoA 217)
const GM_PC_PROJ := -32         # PCProj_init.gml:9 (ProjectileFriendly: beam / FIRE flame)
const GM_PC := -33              # PC_init.gml:11
const GM_HOSTILE_PROJ := -34    # Projectile_init.gml:5-6 (-272 then -34: last call wins)
const GM_RAFT := -34            # PlatformRaft_init_2.gml:8
const GM_CHALLENGE_SECRET := -36  # Challenge_Secret01_init_2.gml:1 min(pc.depth_def -33, -15) - 3
                                # (also the authored NPC_9 / NPC_1 `_Depth-36` rows)
const GM_DRIP_SPAWNER := -24    # Spawner_Drop_init2.gml:155
const GM_FRONT_OF_TILES := -273 # dl_TILE_DEPTHS last (FG8 -272) - 1: Spawner_Rock_update.gml:29,
                                # init_RisingBubble (obj 242 init2)
const GM_FG_FIRST := -128       # g_Create.gml:786 dl_TILE_DEPTHS FG1 (nearest FG slot to sprites)
const GM_FLYER := -248          # <Ache|Bago|Boon|FieryMoa|Girubokku|Mau|Moa|Moby|Ra|Stalfoon>_init2
                                # GO_depth_init(-248): in front of FG1..FG6 (-128..-240),
                                # behind FG7/FG8 (-256/-272) (g_Create.gml:786-793).
                                # Not Moa ver 3 (Moa_init2.gml:27-31 DEPTH1 = 275)

# --- tile bands (mirrored from their builders) --------------------------------
const UNSET := 0                # Node2D default z; no layer below may equal it
const RUNTIME_TILE := 40        # tile_world.gd / main.gd runtime tile layers (crumble,
                                # MKH reveal) — port construct above every BG layer
const TILE_FG_BASE := 60        # scene_loader.gd:354 FG layer z = 60 + file layer index
                                # (always > 60; BG layers use the bare index, < 45)

# --- sprite band (GM -16 .. -34) ----------------------------------------------
const GOB2 := 45                # GM_GOB2: behind every GOB (48) and the GM -24 drip
                                # spawner (spawner.gd z 46), above every BG tile
                                # layer (bare index < TILE_LAYERS_MAX) and RUNTIME_TILE
const DRIP_SPAWNER := 46       # GM_DRIP_SPAWNER (spawner.gd drop kind)
const GOB := 48                # GM_GOB: default enemy / GameObjectB layer
const PC_PROJ := 49             # GM_PC_PROJ: in front of GOBs, behind the PC
const PC := 50                  # GM_PC
const HOSTILE_PROJ := 51        # GM_HOSTILE_PROJ: in front of the PC
const RAFT := 51                # GM_RAFT: in front of the PC (ties HOSTILE_PROJ like GM)
const CHALLENGE_SECRET := 52    # GM_CHALLENGE_SECRET: in front of PC + hostile shots,
                                # behind every FG tile layer

# --- in front of the FG tiles ---------------------------------------------------
const FLYER_FLOOR := 60         # GM_FLYER floor: above every sprite band, below every
                                # FG tile layer (> 60); flyer_z() lifts it per scene
const TILE_LAYERS_MAX := 15     # most layers in any rm_tile_data room (MazIs_243;
                                # probe_services census pins it)
const HUD := 80                 # HUD_Create.gml:8 -264: over FG1..FG7 (<= 60 + 15) and the
                                # flyers. FG8 (-272) should cover it, but the one shipped
                                # FG8 layer (MazIs_243 rows 61-63) never tops a view
const FRONT_OF_TILES := 85      # GM_FRONT_OF_TILES: over every FG layer (<= 60 + 15),
                                # under the fall-scene overlay (fall_scene.gd:110 z 90)

# --- port-only overlays ---------------------------------------------------------
const BLANK := 95               # the empty screen of a room change, over the room and the HUD
const DEBUG_OVERLAY := 100      # main.gd hitbox overlay (--hitboxes); no GM analogue

# --- CanvasLayer.layer indices (not z_index) ------------------------------------
const CL_SURFACE_UI := 4        # main.gd _surface_ui: dialogue and menus (GM Draw events)
const CL_FX := 5                # gee_effects.gd post-process passes (GM Draw GUI Begin)
const CL_UI := 10               # main.gd $UI: effects editor (GM Draw GUI), debug tools


## The sprite band (GM -128 < depth < 0, between FG1 and the BG slots): the
## exact GM depths this table carries. Any other in-band depth has no z here
## (z_for_gm_depth returns NO_Z; the caller keeps its own layer).
const SPRITE_BAND := {
	GM_GOB2: GOB2, GM_DRIP_SPAWNER: DRIP_SPAWNER, GM_GOB: GOB, GM_PC_PROJ: PC_PROJ,
	GM_PC: PC, GM_HOSTILE_PROJ: HOSTILE_PROJ, GM_CHALLENGE_SECRET: CHALLENGE_SECRET,
}
const NO_Z := -1000


## One GM depth -> z path (PORT_CONTRACT §5). `deeper_layers_max_z` = the max
## z of the scene's tile layers whose GM depth is > gm_depth
## (SpikeTrapD.z_for_gm_depth); the node is added after the scene root, so it
## draws OVER that layer by tree order and UNDER the next one up.
##  - depth >= 0: behind every sprite (all sprite-band depths are < 0), in
##    front of exactly the deeper BG slots -- a depth BETWEEN two tile layers
##    (Bagin 129, Leever 259, Geldarm 241, ...) lands between them.
##  - depth <= GM_FG_FIRST (-128): in front of every sprite (FLYER_FLOOR) and of
##    the deeper FG slots (Backwall -145 over FG1/FG2, under FG3+).
##  - sprite band: SPRITE_BAND, else NO_Z.
static func z_for_gm_depth(gm_depth: int, deeper_layers_max_z: int) -> int:
	if gm_depth >= 0:
		return deeper_layers_max_z
	if gm_depth <= GM_FG_FIRST:
		return maxi(FLYER_FLOOR, deeper_layers_max_z)
	return int(SPRITE_BAND.get(gm_depth, NO_Z))


## GO_depth_init(-248) flyer z for the current scene: in front of every tile
## layer GM draws behind depth -248 (BG + FG1..FG6), behind FG7/FG8.
## `deeper_layers_max_z` = the max z of the scene's tile layers whose GM depth
## is > GM_FLYER (SpikeTrapD.z_for_gm_depth). scene_loader orders FG layers by
## file index, which is FG-number ascending in every shipped room, so FG7/FG8
## always sit above that max; the flyer (added after the scene root) wins the
## equal-z tie by tree order. Never below FLYER_FLOOR (in front of the PC band).
static func flyer_z(deeper_layers_max_z: int) -> int:
	return maxi(FLYER_FLOOR, deeper_layers_max_z)
