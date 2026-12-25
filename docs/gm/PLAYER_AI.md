# The player & enemy AI

Deep half of area **1** (player systems) and area **15** (AI) of the
[docs/gm](README.md) set. §1 is the source material for the port's Player
FSM (migration step 6). All `[V]` unless marked.

---

## §1 The player (`Lonk`, object 21; `global.pc`)

41 `gml_Script_PC_*` scripts. Created once at boot (`PC_create(21,0,0)`,
persistent). Ticked at exactly two points per gameplay frame:
`PC_update_1()` at g_Step_A2 #7 and `PC_update_2()` at #19, with
`PC_update_death()` gating the whole frame at #2 and
`PC_update_hitboxes_1a()` at #10 (ENGINE_SPINE §2.3).

### 1.1 The two axes of state

**`state`** — which *world mode* the PC is in
(`gml_Script_PC_init.gml:310-316`):

| state | value | meaning |
|---|---|---|
| `state_NULL` | −1 | pre-init |
| `state_SPAWN` | 0 | room-entry placement/drop-in (`PC_spawn`, 91 lines) |
| `state_NORMAL` | 1 | gameplay |
| `state_RESCUE` | 16 | Fairy-spell rescue flight |
| `state_DROWN` | 224 | liquid death sequence |
| `state_DEAD` | 255 | dead (death pipeline owns the frame) |

**`behavior`** — which *pose/action* within NORMAL
(`PC_init:18-34`, exact order, values 0–16):
`WALK1 0 · WALK2 1 · WALK3 2 · IDLE 3 · DRAWBACK 4 · STAB_STAND 5 ·
CROUCH 6 · STAB_CROUCH 7 · STAB_UP 8 · STAB_DOWN 9 · DAMAGE 10 ·
HOLD_ITEM4 11 · HOLD_ITEM1 12 · HOLD_ITEM2 13 · HOLD_ITEM3 14 ·
HOLD_ITEM5 15 · POSE1 16`.

`PC_set_behavior(n)` (`gml_Script_PC_set_behavior.gml`) just clamps and
assigns — behavior changes are cheap and happen anywhere in the chain.
**`dg_UwU_` is NOT a dispatch table**: it is a 17×8 per-behavior
*draw-transform* grid (xscale/yscale rows 0-1, rotation row 4) consumed by
`PC_udp` (`gml_Script_PC_udp.gml:149-167`) when composing the skin-sheet
pose. Dispatch is the explicit branch chain in `PC_update_1` (§1.2).
(Ledger: an exploration pass mis-called this "behavior dispatch".)

### 1.2 PC_update_1 — the frame brain (541 lines), verified dispatch order

```
PC_update_1a()                            (:17  — always: input/timer preamble)
if state == SPAWN   → PC_spawn(); exit    (:23)
if state == DROWN   → drown sequence …    (:28-151, ends PC_update_1e)
if state == RESCUE  → rescue flight …     (:152-205)
if state != NORMAL  → PC_update_1e; exit  (:206-222)
if g.pc_lock == 0xFFFFFF → 1d+1e; exit    (:224-232 — full control lock)
rescue drop-off targeting (Fairy spell)   (:233-328; Boss-arena clamped)
if HoldItem_timer   → PC_update_hold_item(); exit          (:329-339)
if is_cucco         → cucco mini-brain; exit               (:341-423)
if is_fairy         → fairy 8-dir flight; exit             (:425-467)
if stun_timer       → DAMAGE chain; exit                   (:469-481)
if EnterRoom_control_timer → auto-walk-in chain; exit      (:484-500)
——— NORMAL with control ———                                (:501-541)
latch Input.hHeld/vHeld/cPres/dHeld; xScale from held dir
attack_phase == 4 buffer-cancel (press A/R/L/D → phase 0)  (:513-533)
PC_update_stab_frenzy_1()
PC_update_attack_1()      — start/advance attacks, stance select
PC_update_horizontal()    — held dir → hspd accel toward hspd_max
PC_update_vertical()      — jump start/gravity/one-ways/landing (178 lines)
PC_update_attack_2()      — attack timing tail + stance HB handoff
PC_update_1d()            — dirs, tile hazards (1c), wall stop
PC_update_hitboxes_1a()
PC_update_1e()            — frame tail
```

Every early-exit branch runs its own mini-chain and **still ends with
`PC_update_1d/1e` variants** — the tile-hazard pass and the frame-tail
bookkeeping are unconditional invariants, which any FSM port must preserve
per-state, not hoist.

### 1.3 The sub-script contracts

| script | lines | duty |
|---|---|---|
| `PC_update_1a` | 134 | preamble: processed input latches, timers, dev toggles |
| `PC_update_1b` | 25 | **the X-move applier + water-slow protocol**: `control_MOVE1` → `updateX()` only when `!(counter1 & 1)` (half speed), `control_MOVE2` → `!(counter1 & 3)` (quarter speed); water-step SFX on counter1 cadence (`:1-26`) |
| `PC_update_1c` | 273 | tile hazards: liquids (sets the `control` bits 1b reads), spikes, break/crumble, doors, pipes |
| `PC_update_1d` | 21 | derive `hspd_dir`/`vspd_dir` from byte signs → **calls `PC_update_1c()`** → wall stop (`cs & 3 → hspd = 0`) |
| `PC_update_1e` | 9 | frame tail: `g.last_pc_x/y` (+view distances — spawners/camera read these), StabFrenzy release |
| `PC_update_horizontal` | 57 | held dir → hspd ramp toward `hspd_max` (4.4 bytes) |
| `PC_update_vertical` | 178 | jump start (`VSPD_JUMP1/2` by `HSPD_JUMP_HIGH` qualification), the 4-phase gravity ladder (GLOBALS_CONSTANTS §3.4), one-way qualification, landing (`LANDING_DURATION 8` → crouch pose via `PC_update_2`) |
| `PC_update_attack_1/2` | 37/61 | attack begin (stance from crouch/air + held dir; STAB_UP/DOWN require jump); phase/timer advance; `attack_phase` 0 idle → 1 windup (6f) → 2 active (32f) → 4 recovery-buffer |
| `PC_update_stab_frenzy_1` | — | the charge-attack mod counter (`DURATION 50`) |
| `PC_update_hold_item` | — | HOLD_ITEM ceremony (112f freeze, item over head) |
| `PC_update_hitboxes_1a` | — | body/sword/shield HB refresh (GM_ARCHITECTURE §4-5) |
| `PC_take_damage` | — | damage entry: iframes (timer_b units), stun, `VSPD_DAMAGE` pop, DAMAGE behavior |
| `PC_update_death` | 11 | the g_Step_A2 gate; true while death pipeline owns the frame |
| `PC_spawn` | 91 | SPAWN state: entry walk/drop until control handoff |
| `PC_update_2` | 19 | post-world pass: landing-crouch behavior; **iframe flicker gate** around 2a/2b (`:8-16` — skips draw-prep every other frame while `tmr_invulnerable/iframes` 1-2); `update_explored_data()` |
| `PC_update_2a` | 17 | camera vars + `PC_udp()` (pose/sprite compose) under the same flicker gate |
| `PC_update_2b` | 129 | sword vs world: the SCS point scan (GM_ARCHITECTURE §5) |
| `PC_udp` (+`_cucco`) | — | behavior → skin-sheet pose via `dm_skins` columns + `dg_UwU_` transforms |
| `PC_Room_Start` | — | per-room reset (called from g_Room_Start tail) |

Form flags `is_fairy` / `is_cucco` swap in the alternate mini-brains
(fairy: 8-dir flight, sword off, `HSPD_FAIRY 24`; cucco: own crouch/frenzy
rules and hspd caps) — in a port FSM these are parallel state machines, not
behaviors.

### 1.4 FSM-port checklist (what step 6 must preserve)

1. The **early-exit ladder order**: SPAWN → DROWN → RESCUE → non-NORMAL →
   full-lock → hold-item → cucco → fairy → **stun** → **entry-walk** →
   normal. Stun beats entry-walk; hold-item beats both.
2. Per-branch chain composition (which of 1b/walk/vertical/1d/1e each branch
   runs — see §1.2/§1.3); 1d always implies the 1c hazard pass.
3. The `attack_phase` protocol incl. phase 4 buffer-cancel inputs and the
   StabFrenzy alternate mask (`PC_update_1:513-533`).
4. The `control` bits handshake between 1c (writer) and 1b (reader) — the
   water/swamp slow.
5. `x_change1/x_change2` snapshots happen OUTSIDE the PC (g_Step_A2 #8/#13)
   — rider/pushback accounting is frame-order dependent.
6. The iframe flicker gate lives in `PC_update_2/2a`, not in the draw.
7. `jump_tokens = 1 + (FEATHER)` — double jump is an item property.

---

## §2 Enemy AI

### 2.1 The dispatch model

Enemies own no events. `GameObject_create` binds six scripts per object
name from `g.dm_go_scr` (`"_ini1"+name`, `"_ini2"`, `"_updt"`, `"_udp"`,
`"_draw_"`, `"_iend"` — `gml_Script_GameObject_create_1a.gml`), and
`go_mgr` calls `scr_step` (= the `_updt` binding) per live slot
(ENGINE_SPINE §2.4). The naming convention is per-enemy:
`<Name>_init2` (config), `<Name>_update` (brain), `<Name>_udp` (pose
select), `<Name>_draw` (layered draws).

### 2.2 Shared brains (script anchors)

| brain | script(s) | shape |
|---|---|---|
| Fencer patrol/duel | `gml_Script_Enemy_update_1.gml` | 3-zone dance (patrol / approach / mirror-dance), stance-read attacks — Goriya/Daira/Geru/Moblin variants |
| Ledge pacer | `Enemy_update_2/3` | walk + ledge turn (Zora family) |
| Hop turret | `gml_Script_Octorok_update.gml` | 128f hop cadence, apex spit; v2 adds wall-bounce walk + grounded spit |
| Duel sentry | `gml_Script_IronKnuckle_update.gml` | pace legs, guard high/low, revenge flurry |
| Boss chain | `gml_Script_Boss_update_1..5.gml` | shared boss frame (no gravity — canon #5), arena clamps, stride legs (`_3a/_3b`) |
| Ground movers | `Megmat/Lowder/Wosu/Wheep_update` | gravity walkers, cliff/wall policies |
| Jumpers | `Tektite/Stalfos/Fokka_update` | leap cadences, sword arms |
| Ambushers | `Ache/Deeler/Boon/Ra_update` | roost/thread/bomber/sine flyers |
| Emplacements | `Atta/Bagin/Geldarm/Leever/Zora/Magnot_update` | rooted/cycling attackers |
| Casters | `Mago/Wizard(+Guma/Doom throwers)_update` | teleport cycles (counter 255 countdown), volleys |
| Spawner children | `Bago/Grunt/Moby/Mau/Wosu` + `Spawner_*_update` | view-edge streamers (INTERACTIONS matrix row) |

Port equivalents + probe pins: `godot/scripts/enemy_*.gd`,
`godot/tests/probe_enemy_ai.gd` (~250 checks) `[P]`.

### 2.3 The data-driven roster (mechanically generated from the
GM-extracted `godot/data/enemies.json`; 30 ai-tagged entries)

| object | ai brain | arch | hp | xp | spd | h | projectile | pal |
|---|---|---|---|---|---|---|---|---|
| Ache01 | ache | float | 2 | 3 | 8 | 16 | fireball1 | BLU |
| Aneru01 | octorok | walk | 3 | 5 | 8 | 16 | rock2 | RED |
| Atta01 | atta | walk | 2 | 2 | 10 | 16 | flame2 | ORG |
| Bagin01 | bagin | float | 2 | 2 | 6 | 16 | risingbubble | RED |
| Blaze01 | — | float | 1 | 2 | 10 | 16 | — | RED |
| Boggnipp01 | — | hop | 3 | 5 | 16 | 16 | — | ORG |
| Boon01 | boon | float | 2 | 5 | 10 | 16 | rock3 | ORG |
| DairA | daira | walk | 10 | 50 | 12 | 32 | axe | RED |
| DeelA | deeler | float | 3 | 5 | 6 | 16 | — | RED |
| DoomA | doomknocker | walk | 10 | 70 | 12 | 32 | mace2 | BLU |
| FokkA | fokka | hop | 10 | 100 | 24 | 32 | swordbeam_e | BLU |
| FokuA | fokka | walk | 8 | 50 | 12 | 32 | flame2 | RED |
| GeldA | geldarm | walk | 6 | 15 | 4 | 16 | — | ORG |
| GoriA | goriya | walk | 8 | 30 | 12 | 32 | boomerang | ORG |
| GumaA | guma | walk | 10 | 50 | 8 | 32 | bolo | ORG |
| LeevA | leever | walk | 4 | 10 | 8 | 16 | — | ORG |
| LowdA | lowder | walk | 2 | 2 | 8 | 16 | — | ORG |
| MagnA | magnot | float | 4 | 10 | 6 | 16 | — | PUR |
| MagoA | caster | float | 6 | 50 | 8 | 32 | flame1 | RED |
| MegmA | megmat | walk | 2 | 3 | 12 | 16 | — | ORG |
| Moa_B | — | float | 4 | 10 | 8 | 16 | — | PUR |
| Ra__A | ra | float | 2 | 3 | 8 | 16 | — | PUR |
| Snaraa | — | float | 4 | 10 | 8 | 16 | — | PUR |
| StalA | stalfos | hop | 6 | 30 | 16 | 32 | — | BLU |
| Stallakk | stalfos | walk | 6 | 30 | 12 | 32 | — | ORG |
| TektA | tektite | hop | 4 | 10 | 16 | 16 | bullet2 | BLU |
| Wheep | wheep | float | 3 | 5 | 6 | 16 | — | BLU |
| WizaA | caster | float | 6 | 50 | 8 | 32 | soundwave | PUR |
| WosuA | wosu | walk | 2 | 2 | 24 | 32 | flame1 | PUR |
| ZoraA | zora | walk | 6 | 30 | 6 | 32 | bullet2 | BLU |

(`—` = generic walk/float fallback; DEFERRED.md "rare minis" item.)

### 2.4 The named roster (config hardcoded in init2s, not the json;
GML-derived values, probe-pinned `[P]` via `godot/tests/probe_services.gd`)

| object | brain | hp | xp | spd (4.4) | notes |
|---|---|---|---|---|---|
| Octorok01 v1/v2 | hop turret | 4 | 10 | 8 | RED; v2 walks (`abilities&2`); v3 = Octorok2 art PUR; `_EastA_` override BLU hp 12/xp 20 (`gml_Script_Octorok_init2.gml`) |
| GeruA/GeruB | fencer | 8 | 30 | 16 | ORG; sheet 1/2 split |
| MoblA | fencer+spears | 8 | 30 | 16 | ORG |
| MoblB "Grunt" | marcher | 2 | 0 | 16 | spear pulse; spawner-streamed |
| Myu_A | creeper | 2 | 2 | 4 | RED@v2 |
| IrKnA | duel sentry | 16 | 100 | 16 | pal ORG/RED@2/BLU@3; 4 arm overlays |
| Bago01 | leaper | 3 | — | 32 glide | vspd 193 arc; spawner child |
| MobyA | diver | 3 | 2 | 32 | levels off at PC height |
| Mau_A | zigzag | — | 5(v1)/7(v2) | 8 | 64f shots; v2 anti-backstab teleport |
| BubbA | bubble | 1 | — | 16 bounce | sword-immune |
| Bot_A/B, Moa_A, GiruA | simple | — | — | — | port `enemy_bot/float` families |

### 2.5 Bosses

Eight bosses on the `Boss_update` chain + per-boss brains
(`Horsehead/Helmethead/Rebonack/Carock/Gooma/Barba/Thunderbird/ShadowLonk/
Ganon*_update_*`). Draw/anchor models and the Horsehead reference
implementation: GM_ARCHITECTURE §8; per-boss deep dives are scheduled with
the boss-chain migration step, not here. Boss HP rows come from `dl_HP`
indices (`hp_idx`), arena geometry from `Boss_init_2` (GM_ARCHITECTURE §1
boss-anchor note).
