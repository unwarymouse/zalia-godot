class_name PlayerFlame
extends PlayerShot
## The flame a stab throws while the FIRE spell is up (PCProj TypeID_FIRE), not the enemies'
## Flame1. It has no lifetime (timeout_FIRE1 = 0) and flies on through whatever it burns;
## burnable tiles put it out (extinguish).
## `position` = GM x / y, its centre.

static var _tex: Texture2D


func setup(px: int, py: int, dir: int) -> void:
	position = Vector2(px, py)
	_launch(dir)
	if _tex == null:
		_tex = load("res://assets/enemies/spr_Flame1_0.png")


func type_bits() -> int:
	return 2


func origin() -> Vector2:
	return position - Vector2(4, 8)


## Its state goes straight to 0 (BurnableMgr_update.gml): no sparkle.
func extinguish() -> void:
	_spent = true
	hspd = 0
	_disint = 254


func _step_life() -> bool:
	if not _spent:
		GameAudio.fire_request()       # update_pc_proj.gml:36 aud_play_fire(1), every frame
	return true


func _sprite() -> Texture2D:
	return _tex


func _flip_v() -> bool:
	return (GameObj.gcounter1 & 4) != 0   # usd_pc_proj_1a.gml:17-19
