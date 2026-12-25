# Playtest Round 2 — defect ledger + fix plan

Intake: user playtest of build 2026-07-11 9:06 AM. Same discipline as
notes/PLAYTEST_R1_DEFECTS.md — GML-cited research per defect, STATUS lines,
gate = full 7-probe suite w/ ZERO SCRIPT ERRORs + fresh export.

---

## R2-D1: Title screen never animates — the logo/story crawl never appears

**User report (2026-07-12, w/ GM screenshots):** GM boots to the sword/sea
star-field, then the animation starts: the ZELDA II logo scrolls in and rests
at the top (their screenshot 2). The port shows the initial star-field
forever — "after leaving it for like 30 seconds, the true title never comes
up."

### GM ground truth (update_TitleScreen.gml + Audio_update.gml:5-15)

The crawl clock is slaved to a SILENT duplicate of the title music:

- `Audio_update.gml:5-15`: while `rm_music_theme == "_Title"`, Audio keeps a
  `timing_sound_inst` alive: first `snd_Default_Title_Intro_no_volume`
  (one-shot), then, when the intro finishes, `snd_Default_Title_no_volume`
  looping.
- `update_TitleScreen.gml:7-16`:
  `_RESET = (pos_curr == 0 || pos_curr < pos_prev) && audio_is_playing(snd_Default_Title_no_volume)`.
  The BODY position is 0 **the moment the body loop starts** — so the FIRST
  reset fires right at intro-end (~8.5 s in), and again on every body loop.
- On reset: `cycle_num++`, `counter = COUNTER_START(-1)`, and (in the same
  frame's `!(counter&3)` branch) `title_y = TITLE_Y_RESET (= 142)`.
- From there: `title_y--` every 4th frame while `title_y > 0` → the logo
  scrolls from y=142 up to y=0 (~9.5 s) and RESTS; the scroll resumes when
  `counter>>8 >= SCROLL2_DELAY(8)` (counter 2048 ≈ 34 s into the body) and
  carries the story crawl through; the next body loop resets the cycle.
  Shooting star arms from cycle 2 (`cycle_num > 1`).

**The boot state (title_y = -(story_y+Story_H) = -556) is only ever shown
during the intro music.** Without the body-start reset nothing ever becomes
visible: at counter 2048 the `_count >= 8` clause decrements title_y from
-556 — even FARTHER off-screen.

### Port defect (godot/ui/title_screen.gd tick():174-181)

The W4 documented deviation replaced the silent-stream sync with frame
counting, but the guard is `if _music_frames > intro_frames:` with
`reset = ((_music_frames - intro_frames) % body_frames) == 0` — that fires
first at intro+body (511 + 3578 frames ≈ **68 s**), NOT at body start
(511 frames ≈ 8.5 s). The k=0 reset — the one that reveals the title — is
skipped entirely. (Asset truth: mus_Title_Intro_1a.ogg = 8.519 s = 511 f,
mus_Title_Body_1a.ogg = 59.635 s = 3578 f.)

### Fix

`>` → `>=`: fire the reset at `_music_frames == intro_frames + k*body_frames`
for k ≥ 0. That's the header's own stated intent, and it lands 1 frame before
GM's first body-position poll — inside the already-documented frame-count
deviation. Probe `ttl_` reset pin (probe_ui.gd:659-667, intro=0 wrap at
k*body) stays valid under the same formula.

Edge accepted: with `intro_frames == 0` (headless probes / missing asset)
there is no k=0 fire at frame 0 — the probes rely on that (the cadence test
ticks 8 frames expecting no reset). The real `_Title` theme always has the
intro, so gameplay always gets the k=0 reveal.

**Expected post-fix timeline:** boot → 8.5 s of star-field + intro music →
logo pops to y=142 and scrolls up to rest at y=0 (~18 s mark) → story crawl
scrolls through from ~42 s → loop every ~60 s; shooting star from the second
cycle.

**STATUS: DONE** — title_screen.gd:177 `>` → `>=` + header deviation note
updated; suite 7/7 zero SCRIPT ERRORs; fresh export.

---

## R2-D2: Title screen missing the emulator-style black side bars

**User report:** GM boots with black pillarbox borders left+right (like an
emulator's 4:3 view); as the logo starts rising, both borders scroll off
outward, finishing about when the logo finishes revealing. The port has no
bars at all.

### GM ground truth — the MaskWideView subsystem

- `g_Create.gml:57-60`: `MaskWideView = 1; MaskWideView_W = 112;
  MaskWideView_w = 112; MaskWideView_RESPAWN = 0`. Armed ONCE per app run.
  480-wide view − 2×112 = the 256px NES view, centered.
- `Surface_Step.gml:15-37` (state machine, ticks while nonzero):
  - state 1 (wait): `with (TitleScreen) if (!(counter & 3) && title_y > 0)`
    → state 2 — i.e. the first active logo-scroll frame starts the peel.
  - state 2 (shrink): `MaskWideView_w = max(w - 0.25, 0)` per frame
    (112 / 0.25 = 448 f ≈ 7.5 s; the logo reveal is 142×4 = 568 f — the
    user's "coincides with the reveal" observation).
  - `w <= 0` → `MaskWideView = 0` (dead).
- `Surface_Draw_End.gml:14-18`: two C_BLK1 rects, screen-space: left at
  (viewXL, viewYT, w, viewH), right at (viewXR − w, viewYT, w, viewH).
- `update_TitleScreen.gml:3-6`: pressing Start zeroes both (`w = 0`,
  `MaskWideView = 0`) — FileSelect never shows bars.
- `goto_title_rm.gml:1-5`: re-arms ONLY if `MaskWideView_RESPAWN` (default
  0) — the post-credits title has NO bars. Boot-only visual.

### Fix (title_screen.gd)

Port the subsystem into TitleScreen (the only consumer): consts MASK_W=112 /
MASK_SHRINK=0.25; `static var mask_armed := true` = the g_Create
once-per-app arming (consumed by the first TitleScreen built; the
post-credits title gets none — GM RESPAWN=0); instance `mask_state`/`mask_w`;
tick() runs the Surface_Step ladder after the scroll block + zeroes on
Start; _draw_fg draws the two rects over the view (after the cover, same as
Surface_Draw_End order). Probe pins: MASK_W literal, state-1→2 transition on
a scroll frame, 0.25/frame shrink, death at w<=0.

**STATUS: DONE** — title_screen.gd mask subsystem + 4 msk_ pins in probe_ui;
suite 7/7 zero SCRIPT ERRORs.

---

## R2-D3: FileSelect fairy cursor misaligned (SELECT + REGISTER/name screens)

**User report (w/ GM screenshot + port screenshot t2/):** GM's fairy sits
properly aligned beside Link's doll on the save row; the port's fairy is
off — on the file-select AND the file-naming screen.

### GM ground truth

- The fairy IS the menu cursor: `FileSelect_Draw.gml:115`
  `draw_sprite_(MenuCursor_sprite, 0, MenuCursor_x, MenuCursor_y, PI_MOB_ORG)`
  with `MenuCursor_sprite` = `g.dl_Fairy_SPRITES` 0/1 = sprites 665/666 =
  spr_FairyA/spr_FairyB (g_Create.gml:1094-1096).
- **spr_FairyA/B = 8x16 with origin (4,8)** (sprites_meta.json; GM
  draw_sprite honors the origin) → GM's effective TOP-LEFT is
  `(fairy_x − 4, fairy_y − 8)`.
- Proof of alignment: slot rows put the doll top at `yt+40 + 24i + 1`
  (DOLL_Y1, origin (0,0)) and the fairy at `fairy_y = yt+48+1 + 24i`
  (FAIRY_Y1, Step:248-250) → minus yorig 8 = `yt+41 + 24i` — the fairy's
  top EQUALS the doll's top, side by side (user's GM screenshot).
- The port's `_draw_fairy` (file_select.gd:657-661) draws the texture at
  (x, y) top-left — 4 px right + 8 px low on every screen that uses it
  (MAIN, REGISTER, ELIMINATE — all three call _draw_fairy).

### Fix

`_draw_fairy`: draw at `(x - 4, y - 8)` with the origin citation. The doll
(origin 0,0) and all other FileSelect draws are already correct.

**STATUS: DONE** — file_select.gd _draw_fairy origin compensation; suite 7/7.

---

## R2-D4: Title-screen sword misaligned

**User report (w/ debug pointer):** the port's sword sits too low/right; the
user's debug crosshair marks the correct spot at area (255, 196).

### GM ground truth

Same defect class as R2-D3 (origin ignored). `TitleScreen_Create.gml:288-292`
anchors SWORD_SPR (719 = spr_Title_screen_Sword_1a) at
`(g.rm_w_, rm_h − (h>>1) − 56 − 4)` = (256, 164); the sprite is **16x64 with
origin (8,32)** (sprites_meta) → true top-left = (248, 132); the blade's
bottom-center lands at (256, 196) — the user's pointer (255, 196) confirms
to the pixel. The port's Sprite2D used the raw anchor as top-left: 8 px
right + 32 px low.

### Fix

title_screen.gd sword position → `(RM_W_ − 8, RM_H − 32 − 0x38 − 4 − 32)`
with the origin citation.

**STATUS: DONE** — suite 7/7 zero SCRIPT ERRORs; fresh export.

---

## R2-D5: HUD magic bar missing part of its outline on the left

**User report (w/ GM screenshot + debug pointer at screen x≈120):** the GM
magic bar has a full frame; the port's is open on the left.

### GM ground truth

- HUD_Draw.gml:6-16: fill (525 stretched, C_WHT1) → container cells (644,
  8px stride) → head (646) on top. HUD_Step:85-100: head at MP_X, cells at
  head+8, fill at cells — geometry the port already matches.
- **The art**: extracted spr_stat_meter_head_magic = the white "M" inside a
  FULL blue frame — that frame is the header cell's outline AND the bar's
  left wall (the container tile only has top/bottom/right walls; each
  cell's left wall is its neighbor's right). The port's asset had been
  "recolored to white" by dropping the blue → bare glyph, open left edge.
  Same defect in spr_stat_meter_head_life.

### Fix

Rebuilt both head PNGs from the extracted masters with the SAME normalize
map the container already uses: #FFFFFF → #FCFCFC (WHT1), #0000FF →
#2038EC (the rendered frame blue). No code change; hud.gd header updated.

**STATUS: DONE** — assets/ui/spr_stat_meter_head_{magic,life}_0.png rebuilt.

---

## R2-D6: Enemy death explosion draws only half the burst

**User report (w/ screenshot t2/1_WestA_003..., bot in dstate EXPLODE):**
the death explosion is "partially clipped — only half of it drawn".

### GM ground truth

- `GOB_draw_death_explosions.gml`: each poof is drawn **TWICE at the same
  anchor — xscale +1 AND xscale −1** (PI_MOB_ORG). The sprite art
  (377/379 = spr_Explosion1A/1B, 16x16 origin (8,8)) is a HALF-burst; the
  mirror pair composes the full symmetric explosion. The port drew ONE
  unmirrored copy = literally half the art.
- `state_EXPLODE_step.gml:56-75` (timer counts down from
  explosion_DURATION1 = 37, init_vars_go_2a:3):
  - sprite = **379 (1B) while 8 ≤ timer ≤ 23, else 377 (1A)** (the port's
    old 4-frame alternation was invented);
  - `explosion_yscale = sign_(g.counter1 & 4)` — the burst y-flips with the
    GLOBAL counter (sign_(0) = −1: flipped when the bit is clear);
  - `explosion_count = max(hh >> 4, 1)` — one poof per 16px of body height,
    stacked +16 apart, `explosion_y` = sprite top + 8 (= body top with the
    (8,8) origin);
  - `can_draw_self = timer >= 24` — GM keeps the CORPSE drawn (stun-flash)
    for the first 13 frames. **Port residual**: enemies hide the body for
    the whole EXPLODE (every enemy _draw early-returns) — logged in
    DEFERRED, not part of this fix.

### Fix

game_obj.gd death_draw(): pre-compose base+mirror (and the y-flipped
variant) per sprite at load; draw the timer-windowed variant, gcounter1
y-flip, height-stacked count, anchored at body top.

**STATUS: DONE** — suite 7/7 zero SCRIPT ERRORs; fresh export.

---

## R2-D8: Small enemies wrongly slide on sword hits (GM: they freeze in place)

**User report:** small enemies (octorok, bots, fish, aches, bats, bubbles)
should NOT get knocked back — they freeze in place, flash hitstun, even hang
mid-air. Only the large walkers (Goriya/Daira/Iron Knuckle/Stalfos/Fokkeru)
and standing bosses knock back; the big bosses (Barba/mounted Rebonack/
Carock/Thunderbird) don't. Link recoils slightly when his sword strikes a
solid or a large enemy.

### GM ground truth (two disjoint censuses)

- `damage_gob.gml:18-28` → `pushback_pc_and_go`: EVERY non-lethal sword hit
  (arg2=0) sets the enemy's `hspd_pushback` ±12 (doubled to ±24 — the stun
  set at :7 precedes it, `set_go_hspd_pushbback.gml`) AND shoves the PC 4
  away w/ `g.control1_timer = Pushback_DURATION` (`pushback_pc_and_go.gml`;
  skipped while downstabbing — pogo instead). Projectile/spell hits pass
  arg2=1 → enemy side only.
- **CONSUMPTION is per-family**: only 13 updates run `GOB_update_1`
  (hspd = hspd_pushback, decay 1/f): Enemy_update_1 (Daira/Goriya/Moblin
  generics), Stalfos, IronKnuckle, Geru, Fokka, Fokkeru, Doomknocker,
  Stallakk, Stalfoon, Zora, Aruroda, Guma, and Boss_update_2 (standing GOB
  bosses). Everyone else's pushback goes STALE — small enemies never slide.
- **19 updates open with `if (stun_timer) { GOB_update_2(); exit; }`** —
  hitstun = a FULL freeze (no gravity: mid-air enemies HANG) while
  GOB_update_2→GOB_update_2a keeps sword/projectile/touch interactions
  live: Bot(+Myu), Octorok, Grunt, Ache, Deeler, Boon, Bago, Moa, Moby,
  Bubble, Tektite, Megmat, Lowder, Leever, Bagin, Snaraa, Boggnipp, Capper,
  Gellzem. (Wosu/Wheep/Mau/Giru/Atta/Geldarm have NO stun gate; Mago/Wizard
  zero the stun.)
- Node2D big bosses never run either — no knockback ✓ (port already
  matches). PC recoil on clank/solid body: `pc_sword_colliding_solid_body`
  → pushback_pc_and_go ✓ (port already matches).

### Port defect

The port SET the pushback correctly (shared resolve_sword_hit →
damage_from_sword) but CONSUMED it family-wide — `pushback_tick()` ran in
bot/bago/ambush/ground/caster/jumper/walker/emplace regardless of kind, so
small enemies slid ~18px (scratch-probe measured). Stun freezes were also
partial (bots kept falling + stepping; floats kept flying).

### Fix

New `GameObj.stun_freeze_tick()` (freeze + live interactions) + per-kind
pushback gating to the GM censuses:
- enemy_bot (Bot/Myu): freeze; pushback consume REMOVED.
- enemy_bago: freeze now keeps interactions; consume REMOVED.
- enemy_ambush (Ache/Deeler/Boon/Ra): consume REMOVED (freeze already ok).
- enemy_ground: consume gated to STALLAKK only.
- enemy_caster: consume gated to GUMA/DOOMKNOCKER.
- enemy_jumper: consume gated off TEKTITE.
- enemy_walker: OCTOROK/GRUNT freeze + consume gated off them.
- enemy_float: MOA/MOBY/BUBBLE stun freeze added (fliers now hang).
- enemy_bubble (BubbA): stun freeze keeps the MP-drain touch live.
- enemy_emplace: consume gated to ZORA/ARURODA.
- enemy_snaraa / enemy_boggnipp: freezes now keep interactions live.

**STATUS: DONE** — suite 7/7 zero SCRIPT ERRORs; fresh export.

---

## R2-D7: Projectile sprite biased right of its hitbox (octorok rock)

**User report (w/ debug screenshot t2/1_WestA_024...):** the rock renders in
the right half of its own hitbox, so it visually clips into Link before the
shield clank.

### GM ground truth

- GM GO identity (`set_xy.gml:13-14`): `xl = x − sprite_index_xoff` — the
  hitbox top-left is the draw anchor minus the MASK origin. Projectiles use
  mask 529 = spr_Placement_08x16 (8x16, origin (4,8), `Projectile_init.gml:3`
  + `GO_set_sprite_index`), and every projectile ART sprite shares that exact
  geometry (sprites_meta: Rock1/Spear/Axe/Bolo/Bullet1/Fireball1/2/
  Boomerang/Mace1/2/Flame1/SoundWave1/beam all [8,16,4,8]) → **art top-left
  = (xl, yt+1)** (DRAW_YOFF = 1, Projectile_init:7). The art column IS the
  hitbox column.
- The port's default projectile draw mirrored `facing > 0` about pivot
  x=16 — for an 8-wide texture that maps [0,8]→[8,16]: art 8px RIGHT of the
  box (the flame2v1 branch already used the correct pivot 8).

### Fix

projectile.gd:506 mirror pivot 16 → 8, draw at (0, 1) per DRAW_YOFF.

**Logged (DEFERRED §Enemies):** GM's projectile hitbox is ww=8 × **hh=16**
(from the mask; `GO_set_sprite_index.gml:4-5`); the port collides with 8x8
rects (body + shield tests, projectile.gd:366/381). Behavioral — needs its
own slice.

**STATUS: DONE** — suite 7/7 zero SCRIPT ERRORs; fresh export.

