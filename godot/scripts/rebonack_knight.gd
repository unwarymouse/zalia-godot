class_name RebonackKnight
extends EnemyWalker
## Rebonack phase-2 dismounted knight (GM obj 30 = Rebonack01B). Wraps the shared
## Iron-Knuckle brain (EnemyWalker, irkn_brain) but dies with the full BOSS
## ceremony instead of the 37f enemy poof, because RebonackB's object chain is
## `Rebonack01B -> Boss (obj 25) -> Enemy -> ...` (objects.json) -- a Boss-chain
## object. Its data row `data_go_scr(o_name, 386, 424, 425, 426, 652, 385)`
## (GameObjectData_Create.gml:839) binds Boss_init_1 + RebonackB_init2 (which
## calls IronKnuckle_init2, so the IrKn brain is the fighting brain) + Boss_end;
## RebonackB_update.gml:1-3,45 routes death through Boss_update_end / Boss_update_5.
##
## Death chain (all cited in GameObj.boss_death_tick):
##   Boss_update_5.gml       -> pending_death, stun = EXPLODE_DELAY1 = 127 (the
##                              127f dying strobe; init_vars_gob_1a.gml:5)
##   Boss_update_end.gml      -> stop music + chain-kill every live gob/Spawner,
##                              state = state_EXPLODE
##   state_EXPLODE_step.gml   -> the 255f shower (Boss_update_5 timer = 255),
##                              flash at BOSS_DEATH_FLASH_CUE = 104, then state_DROP
##   state_DROP_step.gml      -> DROP_ID = 0 (GObjData:840) so NO item drops; the
##                              "DROP" is the XP award only. The horse (BossRebonack)
##                              awards it (dl_XP_DEFAULT[25] = 300, +1 for
##                              xp==300 && is_ancestor 30 = 301, state_DROP_step:15).


## Build the knight with the exact IrKnA ver-3 configuration EnemyWalker.make uses
## (the port maps RebonackB's beam-armed IronKnuckle brain to the ver-3 Iron
## Knuckle -- abilities |= 32 sword beam, IronKnuckle_init2.gml:94 is_ancestor 30),
## then tag it a boss so its death runs the ceremony above. Reuses EnemyWalker's
## shared construction statics; the IrKnA arm mirrors EnemyWalker.make's "IrKnA"
## branch verbatim (enemy_walker.gd is fenced, so it is replicated, not shared).
static func make_knight() -> RebonackKnight:
	var w := RebonackKnight.new()
	EnemyWalker._apply_def(w, EnemyWalker._def_for("IrKnA", 3),
		EnemyWalker.Kind.MOBLIN, 3, false)
	w.irkn_brain = true
	w.attack_dist_px = 28
	w.hspd = HSPD_PACE                   # IronKnuckle_init2.gml:16, :21
	w.timer = 1
	w._irkn_beam = true                  # abilities&32 sword beam (IronKnuckle_init2:94)
	w.shield_idx = 1                     # ShieldHB_idx = LOW (always up)
	for n in ["Attack_high_Draw", "Attack_high_Stab", "Attack_low_Draw", "Attack_low_Stab"]:
		w._irkn_arm.append(load("res://assets/enemies/spr_Iron_Knuckle_%s_0.png" % n))
	w._irkn_walk2 = load("res://assets/enemies/spr_Iron_Knuckle_Walk2_0.png")
	w._irkn_idle2 = load("res://assets/enemies/spr_Iron_Knuckle_Idle2_0.png")
	w.is_boss = true                     # RebonackB is a Boss (obj 25 chain)
	# GM-fidelity ruling (2026-07-11): RebonackB01's own HP row, not IrKnA's --
	# HP_IDX 17 (GObjData:840 5th col) -> dl_HP_DEFAULT[17] = 48 (init_data_hp
	# index 17). XP stays 0 on the knight: the horse pays the 301 (state_DROP).
	w.set_vitals(48, 0)
	return w


## The shared EnemyWalker.tick() calls death_tick() (virtual) at its top; routing
## it to boss_death_tick() swaps the entire death path to the boss ceremony while
## the live IronKnuckle fight (make_knight config) runs unchanged. boss_death_tick
## also carries the safety net that arms the ceremony if HP ever reaches 0.
func death_tick() -> bool:
	return boss_death_tick() if is_boss else super()      # an item guard dies as no boss


var arena: BossDirector = null            # the horse's (arena_x, arena_xl, arena_w)


## RebonackB_udp.gml:3-4
func udp() -> void:
	if _boss_pending:
		hspd = 0
	super()


## RebonackB_update.gml:21-45 round the shared Iron Knuckle script. update_EF11 runs
## up to three times a frame, so his stun is a third as long.
func _tick_live(player: Player) -> void:
	vitals_tick()
	_irkn_shield(player)
	if enemy_shield_clank(player):
		return
	if arena != null and arena.arena_w > 0 \
			and (xl + 2 < arena.arena_xl or xl + ww - 2 > arena.arena_xl + arena.arena_w):
		var side := (arena.arena_w >> 1) - ((ww >> 1) - 2)
		xl = arena.arena_x + (side if xl + (ww >> 1) > arena.arena_x else -side) - (ww >> 1)
	attack_tokens = GameObj.gcounter1 & 64
	super(player)
	if go_ocs() == 0 and cur_hp > 0:
		gob_2(player)


## Boss death visuals (mirrors BossGooma._draw): the 255f explosion shower over the
## frozen body until the flash cue, the body during the 127f dying strobe (the
## modulate flash is applied by boss_death_tick), else the live Iron-Knuckle
## composite. Fully overrides EnemyWalker._draw, whose `dstate != NORMAL` branch
## would draw the enemy poof (death_draw) instead of the boss shower.
func _draw() -> void:
	if _boss_explo > 0:
		boss_explo_draw()
		if _boss_explo < BOSS_FLASH_CUE:
			return                       # body gone once the flash cue passes
	elif dstate != DState.NORMAL and _boss_dying <= 0 and not death_body_visible():
		death_draw()                     # safety: a boss should never reach here
		return
	# NORMAL, the 127f strobe (_boss_dying > 0), or the early shower (>= flash cue):
	# the live Iron-Knuckle body composite.
	_draw_irkn()
