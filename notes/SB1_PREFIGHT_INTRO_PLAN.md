# Cutscene_ShadowBoss_1 — the Shadow pre-fight intro (session 32, task #174)

User-set (2026-07-13): port obj 285 `Cutscene_ShadowBoss_1` — the last unported
quest-1 cinematic (camera latch, the Shadow moulding out of Link, BGR
blackout). The ShadowLonk duel itself + SB2 (post-fight) already ship; this is
the presentation beat between room entry and the duel. Leader-coded.

STATUS: `[ ]` open · `[~]` coded, unverified · `[x]` verified (suite 7/7 + soak).

## GM ground truth (all read this session)

Objects (Cutscene_ShadowBoss_init.gml): `TK_OBJ = 146` (NPC_A — the Triforce
Keeper old man, spawn PalcG_064 x728,y352 dlg 09_11_), `BOSS_OBJ = 35`
(ShadowBoss, spawn x576,y432, `_Arena_x200` = 512). Room `_PalcG_36`.

### init (Cutscene_ShadowBoss_1_init.gml)
- Already defeated (`Cutscene_ShadowBoss_update_1a` = dm_quests[defeated dk]):
  spawn obj 286 (SB2) at `sub_state_DONE` with ARENA_X = g.rm_w_ and destroy
  self (:20-34). Port: SB2 is room-keyed at populate and its setup() already
  maps the defeat key to Sub.DONE — SB1 just frees itself.

### update (Cutscene_ShadowBoss_1_update.gml)
- :1-4 wait out ChangeRoom/EnterRoom timers (port: populate happens after).
- PRE (:5-49, every frame while `!g.cutscene` and not defeated):
  - TK: `counter=(counter+1)&255`, quest 1 `tri_can_draw = 1`, `sub_state = 1`
    (= update_EF11 presentation only → the keeper is NOT talkable while SB1
    lives; NPC_A_update.gml sub_state 2 is the talk branch).
    tri_can_draw=1 draw anchor (NPC_A_udp:19-26 + NPC_A_draw): triforce at
    (drawX - 24, drawY - 1), palette pulsed by triforce_pal_update
    ((g.counter1>>2)&3 — the SB2 tri_mat cycle).
  - `viewXC() >= ARENA_X` (512) → `set_camera_xy(ARENA_X - viewW_(), viewYT())`
    = camera CENTRE pinned at ARENA_X; `view_lock_boss = 3`; `pc.hspd = 0`.
  - Once `!pc.ogr`: solid_clip_correction, `PC_set_behavior(behavior_IDLE)`,
    `xScale = 1`, `pc_lock = 16777215`, `cutscene = 1`, part = 1,
    `cutscene_timer = 255` (:31-47).
- Every frame from here: `triforce_pal_update()` (:50).
- PART 1 (:57-96, timer 255→0): TK `sub_state = 0` (hidden) EXCEPT the
  flicker: `timer >= 80 && (timer >= 192 || timer & 1)` → visible;
  `counter += (timer >= 192)` (anim frozen below 192), tri_can_draw = 1.
  At timer 0: boss `set_xy(pc.x, GROUND_Y - hh_)` (still sub_state 0 = unseen);
  `Flash_Pal/Flash_Bgr/SpellFlash_PC = 64`; timer = 255;
  `BackgroundColor_scene = p.C_MGN3` (= 11343288 = $AD1638 BGR → **#3816AD**);
  `_Cast_Spell`; part = 2.
- PART 2 (:97-121): wait `Flash_Bgr_timer < 1`, then the BLACKOUT:
  `build_pal(C_BLK1 ×8)` written over the BOSS palette slot (palidx_def) and
  over EVERY `BGR{i}_Palette_Index` (i = 1..BGR_Count) in pal_rm_new — the
  whole room art + the boss become #010101 silhouettes on the violet backdrop.
  `_Cast_Spell` again; `audio_stop_sound(mus_rm_inst)` + intr/body = 0
  (music dies). part = 3. Never restored — GM rebuilds palettes on room init.
- PART 3 (:122-149): waits until timer <= CUE (128). At exactly 128:
  boss `set_xy(pc.x, GROUND_Y - hh_)`, `facing_dir = -1`, `vspd = 252` (−4),
  `hspd = 19` (+1.1875), `ogr = 2`, `sub_state++` (0→1 = drawn, update =
  ShadowBoss_udp only). Each frame ≤128: `updateX()`,
  `updateY2(GRAV_ADD=60, TERMINAL_VELOCITY=4)` (init2:24-25), behavior =
  `behavior_DAMAGE`. Land (`yb >= GROUND_Y`): timer = 113,
  `GO_set_sprite(pc.sprite)`, snap to ground, part = 4.
- PART 4 (:150-188, timer 113→0): while timer: behavior = `behavior_CROUCH` +
  ShadowBoss_udp. timer == 1: `Boss_play_battle_music()` (= "_ShadowBoss01",
  ShadowBoss_init2:31-39). timer == 0: `pc_lock = 0`, boss `sub_state++`
  (1→2 = the duel), cutscene off, spawn obj 286 (SB2, dk+1), destroy self.

GROUND_Y (ShadowBoss_init2:4-5) = get_ground_y at arena_x = port
`director.ground_y + 24` (BossDirector convention). cutscene_timer decrements
once per frame (cutscene_update.gml:9-12 — the SB2 `timer` mirror).

## Port design

New `godot/scripts/cutscene_shadowboss1.gd` (CutsceneShadowBoss1, Node2D),
room-keyed in populate for `_PalcG_36` (before the SB2 block, same groups
enemies/cutscenes/spawned). Phases PRE → P1 → P2 → P3 → P4 → DONE (node stays
alive at DONE so the material restore only fires on the next populate).

Seams, matching established conventions:
- Boss hold: `BossShadowLonk.cutscene_wait` — tick() returns before
  frame_gate (GM sub_state 0); wired at the ShadowLonk01 dispatch (populate
  creates the cutscene first). `cs_pose` (skin column) overrides the _draw
  pose while the cutscene drives (DAMAGE = 10 flight, CROUCH = 1 wait;
  player.gd:1084-1087). visible=false until the leap. Release at P4 end:
  cutscene_wait=false, cs_pose=-1, `director.st = DUEL`,
  `director.view_locked = true` (camera stays pinned via _boss_cam_pin, HP
  bar arms — GM Boss_HPBar_udp only runs from sub_state 2).
- Camera: PRE latch mirrors GM — once `cam.position.x >= arena_x` (the
  BossDirector camera proxy + a cam_x_override probe seam), assert
  `mn.cutscene_cam_x = arena_x` + `player.hspd = 0` per frame; once
  `player.ogr == 0` → pc_lock, behavior IDLE, x_scale 1, cutscene_active,
  part 1 timer 255.
- Backdrop: new main.gd override pair `backdrop_override` +
  `backdrop_override_room` honored by _apply_backdrop when current_room
  matches (GM BackgroundColor_scene is the flash RESTORE target — a mid-duel
  REFLECT cast must restore the violet, not the authored colour). populate
  clears it + re-applies. SB1 sets "#3816AD" at P1 end (the 64f screen_flash
  then plays over it and restores INTO it — GM-exact ordering); SB2
  POST_BATTLE1 re-keys its black set through the same override.
- Blackout: collect the unique ShaderMaterials of the current scene (tile
  layers under mn.current + the bgr1..4 metas), snapshot each `c_to`, set
  every used slot (alpha > 0) to #010101. Restore the snapshots on
  NOTIFICATION_PREDELETE (the node frees on the NEXT populate — room exit or
  death re-entry; GM equivalently rebuilds palettes at room init). The boss:
  swap material+_base_mat to a black-output clone (GM blacks palidx_def; no
  restore — fresh instance per entry; the BLU stun strobe stays untouched,
  GM never blacks PI_MOB_BLU).
- Keeper: lazy bind (first NPC in "enemies", SB2 _hide_tk_npc pattern).
  While SB1 lives: `talk_blocked = true` (new npc.gd var checked in
  can_talk — GM forces sub_state 1). PRE: visible + the SB2-style triforce
  drawn at keeper centre + (−24, −1) with tri_mat pulse. P1: visibility =
  the flicker predicate; anim hold below 192 by re-pinning npc.counter.
  P1 end onward: visible = false (GM sub_state 0 forever).
- Sounds/flashes: mn.screen_flash(64) + player.spell_flash_timer = 64 +
  local flash mirror (the SB2 convention folding GM Flash_Pal into the
  screen flash); "_Cast_Spell" ×2; mn.stop_music() at P2;
  mn._play_music("_ShadowBoss01") at P4 timer 1.
- Already defeated at setup(): free self (SB2@DONE covers the replay).

Approximations (recorded, GM-cited): SB2 spawns at populate instead of at P4
end (W8 convention — BATTLE1 idles till the defeat key); the P1 keeper anim
hold re-pins counter after the NPC's own tick (+1 constant offset); GM ogr=2
on the boss has no port field (flight is implicit); the PRE camera re-latch
is x-only (GM also passes viewYT — Link stands still, same result).

## The changes
- [x] C1. `cutscene_shadowboss1.gd` — the phase machine above (+ static
      `tk_flicker_visible(timer, frame_odd)` + `_black_material()` /
      `_restore_materials()` seams for pins).
- [x] C2. boss_shadowlonk.gd: `cutscene_wait` + `cs_pose` + tick hold +
      draw pose override.
- [x] C3. main.gd: room-key SB1 in populate; wire `cutscene_wait` + the SB1
      backref at the ShadowLonk01 dispatch; `backdrop_override(_room)` +
      _apply_backdrop hook + populate clear/re-apply.
- [x] C4. npc.gd `talk_blocked` in can_talk; cutscene_shadowboss2.gd
      POST_BATTLE1 routes its black through the override.
- [x] P. pins (probe_palace): flicker truth-table (200 solid / 150 odd-only /
      79 hidden); C_MGN3 = #3816AD; leap literals (vspd 252, hspd 19, CUE 128,
      land timer 113, seed 255, flash 64); cutscene_wait holds director at
      WAITING under an at-arena camera; blackout+restore round-trip on a
      built layer material.
- [x] V. `--headless --import` + suite 7/7 (0 SCRIPT ERROR) + PalcG_064 soak
      (spawncell at the arena approach) + export + DEFERRED/HANDOFF/memory.
