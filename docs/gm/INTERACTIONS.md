# Object interactions

Area **4** of the [docs/gm](README.md) set — how objects talk. Assumes
[ENGINE_SPINE.md](ENGINE_SPINE.md) (frame order) and the system docs.

---

## §A The interaction matrix

| # | channel | mechanism | key scripts | detail |
|---|---|---|---|---|
| 1 | PC sword → enemy body | SwordHB/SwordHB2 rect vs BodyHB + react_sword mask; cs bit 32 one-hit latch | `GOB_body_collide_pc_sword`, `damage_gob` | GM_ARCHITECTURE §5-7 |
| 2 | Enemy weapon → PC | enemy SwordHB rects vs PC body/ShieldHB (stance-height clank) | `GOB_sword_collision_2a`, `PC_take_damage` | GM_ARCHITECTURE §6 |
| 3 | Body touch | cs bit 16 (PC overlap) → contact damage in the enemy's own step | per-enemy `_update` | GM_ARCHITECTURE §4 |
| 4 | Actor ↔ tiles | CS sensor points vs `dg_solid` (+one-way qual) | `update_cs_points_1`, `csBtmColliding_1a` | GM_ARCHITECTURE §2-3 |
| 5 | PC sword → tiles | SCS point scan vs break grids, 2×2 block align | `PC_update_2b` | GM_ARCHITECTURE §5 |
| 6 | Hostile projectile ↔ PC | GOC pool step; shield-height clank; REFLECT returns | `Projectile*_update`, `dl_ProjVuln` | GM_ARCHITECTURE §6 |
| 7 | PC projectiles → enemy | react_proj masks (beam clanks off bosses) | `update_pc_proj*` | GM_ARCHITECTURE §7 |
| 8 | Spawner → child | frame-cadenced `GameObject_create` with computed `_XL/_YT`; children carry no dk_spawn | `Spawner_*_update`, `enemy_spawn_1/2` | PLAYER_AI §2.2 |
| 9 | Spawn table → instance | `dm_spawn` rows + `_Spawn_Permission` consumed/restored; PRIO at entry, PRXM streamed | `g_Room_Start_1a/_2`, `update_go_spawn_1b` | ENGINE_SPINE §1.4/§2.4 |
| 10 | Challenge → world | tracked-instance grid polled by state; completion → `f.dm_challenges` + door/barrier release | `Challenge_*_update` | §C4 below |
| 11 | Cutscene → world | sub_state machines mutating pc_lock/tiles/spawn keys | `Cutscene_*_update` | §C7 |
| 12 | Item ↔ PC ↔ `f` | touch → `item_acquired` → bitfield/map/pieces; HOLD ceremony freezes PC | `Item_update`, `item_acquired` | SAVE_INVENTORY §2 |
| 13 | Elevator/platform ↔ PC | ride detection via `colliding_elevator` + `x/y_change_prev` carry | `Elevator_update`, `g_Step_A1/A2` snapshots | ENGINE_SPINE §2.3 |
| 14 | NPC ↔ PC | talk trigger → `dialogue_datakey` → DialogueWindow; `gui_state` freezes A2 | `NPC_activate_dialogue`, `update_Dialogue` | PRESENTATION_UI §3.3 |
| 15 | Doors/keys/locks | LoDoA counter vs `f.dm_keys`/`dm_openedLocks` | `LoDo*` scripts | SAVE_INVENTORY §2.2 |
| 16 | BurnableMgr ↔ torches | per-frame burnable scan after the pools | `BurnableMgr_update` | ENGINE_SPINE §2.3 #17 |
| 17 | go_mgr ↔ everything | slot lists as liveness registry; `state` flag protocol; 4-frame destroy | `update_GameObjectMgr` | ENGINE_SPINE §2.4 |

## §B How objects communicate (the mechanisms)

1. **Direct instance-field reads** — everything reads `global.pc.*`
   (position, stance, state) freely; bosses read arena fields; `with()`
   blocks mutate other instances directly. No message passing anywhere.
2. **Global registries as shared memory** — `dm_spawn`/`dm_rm`/`dm_go_prop`
   rows are the persistent identity and config of every placed thing;
   writing a row *is* the interaction (e.g. a cutscene revoking a spawn key).
3. **The `cs` bitmask as a message channel** — bits 1/2/4/8 = world contact,
   **bit 16 = touching the PC, bit 32 = sword-hit latch** (one hit per
   continuous overlap). Producers: the CS scan + the sword resolver;
   consumers: every enemy brain.
4. **State constants as protocol** — `state_NORMAL/DROP/DEATH1/EXPLODE`
   (GLOBALS_CONSTANTS §3.2): AI code *sets* them, go_mgr and the death
   pipeline *interpret* them; `state 0` means "collect me".
5. **Spawn datakeys as identity** — `dk_spawn` ties an instance back to its
   table row for permissions, dialogue, palettes, depth.
6. **Frame-order dependence** — who runs before whom (ENGINE_SPINE §2.3's
   A2 table) is load-bearing: platforms before the PC (riding), PC before
   enemies (they read this frame's PC), the `x_change1/2` snapshots
   bracketing the pump. The port preserves order inside `combat_tail`
   and main.gd's tick for exactly this reason (ARCHITECTURE §II.3).

## §C Sequence walkthroughs (frame-ordered, cited)

**C1 — PC stabs an enemy.** Attack press → `PC_update_attack_1` sets
stance behavior + `attack_phase 1→2` (PLAYER_AI §1.3) → `PC_update_
hitboxes_1a` places SwordHB at the PC centre (canon #3) → the enemy's own
step (pump slot) calls `GOB_body_collide_pc_sword`: react_sword mask →
damage/clank; `damage_gob` applies hp−, stun 48, mutual pushback; cs|=32
latches → death: `state_EXPLODE→DROP` tail (`GOB_update_2`), drop spawn,
defeat recorded (`f.dm_quests` counters for class-0), spawn permission
stays consumed (GM_ARCHITECTURE §7/§9) → instance destroyed on a 4-frame
cleanup tick (ENGINE_SPINE §2.4).

**C2 — Enemy hits the PC.** Enemy step computes its weapon rect vs the PC
ShieldHB first (stance height match → clank + `GOB_sword_collision_2a`
mutual pushback), else `PC_take_damage`: iframes in timer_b units, stun,
`VSPD_DAMAGE` pop, DAMAGE behavior; the PC's own next `PC_update_1` runs
the stun branch (PLAYER_AI §1.2).

**C3 — Spawner emits.** `Spawner_*_update` (a GOB2, stepped in the reverse
pass) checks `counter1 & 127`, live-count cap, GOC/GOB pool availability →
computes `_X/_Y` from view geometry → `GameObject_create(_X,_Y,obj,ver,-1,
palidx)` (top-left, canon #2); the child has no `dk_spawn` → never tracked
by permissions (matrix #8/#9).

**C4 — Challenge_DefeatAllA completes.**
(`gml_Script_Challenge_DefeatAllA_update.gml:1-45` [V]) sub_state
`INCM_1`: each tracked instance in `dg_status` is polled — dead when gone
or `state == 0`; any live one aborts the pass. All dead →
`f.dm_challenges[challenge_id + "_Complete"] = 1`, delay timer →
`CMPL_1`: the linked `locked_door.counter = −1` (door releases). The
challenge object itself is stepped AFTER the pools each frame
(ENGINE_SPINE §2.4 step 5).

**C5 — Item acquisition.** PC overlap in `Item_update` (IDLE) →
`item_acquired(ITEM_ID)` resolves the class by ID substring → bitfield or
map write on `f` (SAVE_INVENTORY §2.2); HOLD items switch the PC to the
HOLD_ITEM ceremony (112f) before the grant; `sub_state → NONI`; PRIO items
with `dk_spawn` mark consumed so they never respawn (save-persistent).

**C6 — Elevator ride.** PC overlap sets `pc.colliding_elevator`; the
elevator (GOB2) moves in the reverse pass and carries riders through the
`x/y_change_prev` bookkeeping (A1) + the post-pump view/PC snapshots
(A2 #13); on exit-shaft alignment it triggers the type-32 exit. pc_lock
bits released right after `PC_update_1` (`g_Step_A2:19-23`).

**C7 — Cutscene exemplar.** Cutscene objects (family 281) are GOB2
sub_state machines; `cutscene_update()` runs at the end of g_Step (#16)
and `g.cutscene`/`g.pc_lock` gate menus and PC control while they run
(e.g. `Cutscene_CreateWaterfall_update` `:1-35` [V]: waits for spawned
enemies, then coordinates TyellManager/Tyell spawn keys — a world-mutation
through registry writes, mechanism §B2).

---

These mechanisms are the input to the port's signal map
(ARCHITECTURE §III.3): registry writes → typed Resources/services, the cs
channel → explicit method returns, state-protocol → signals
(`combatant_died`, `block_broken`, …), frame order → the preserved tick.
