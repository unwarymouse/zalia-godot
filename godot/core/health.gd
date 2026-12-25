class_name Health
extends RefCounted
## Vitals component (ARCHITECTURE.md §III component, migration step 6c): the
## hp/xp numbers plus the per-swing cooldown and the stun timer. GameObj owns one
## and forwards max_hp/cur_hp/xp_award/hurt_cd/stun_timer as properties, so the
## combat-resolution sites (damage_from_sword / set_pushback / die_start / boss
## death) read and write them unchanged.
##
## Damage RESOLUTION -- who deals it, the pushback, the death pipeline -- stays
## in GameObj (the future CombatResolver's concern), and so does the palette
## flash of a stun (GameObj.pal_flash).

var max_hp := 1
var cur_hp := 1
var xp_award := 2
var hurt_cd := 0     # per-swing cooldown so one stab hits once
var stun_timer := 0  # STUN_DURATION1=48


func set_vitals(hp_val: int, xp_val: int) -> void:
	max_hp = hp_val
	cur_hp = hp_val
	xp_award = xp_val


func tick() -> void:
	if hurt_cd > 0:
		hurt_cd -= 1
	if stun_timer > 0:
		stun_timer -= 1
