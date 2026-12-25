class_name PlayerBeam
extends PlayerShot
## Link's sword beam (PCProj TypeID_BEAM). `position` = GM xl / yt.

# PCProj_init_vars.gml:3-10: CUE1 = 256 - 14 = 242; timeout_BEAM1 = 242 - 32, with the SWORD
# item timeout_BEAM2 = 242 - 60 (spawn_pc_proj.gml:53-60). `life` = CUE1 - timeout.
const LIFE := 32
const LIFE_SWORD := 60
const LIFE_SECOND := 60 - (32 + (14 >> 2))   # CUE2: a second beam may follow this one
const W := 8
const H := 16

var life := LIFE

static var _tex: Texture2D


func setup(px: int, py: int, dir: int) -> void:
	position = Vector2(px, py)
	life = LIFE_SWORD if (Player.items & 32768) else LIFE
	_launch(dir)
	if _tex == null:
		_tex = load("res://assets/enemies/spr_Link_sword_beam_0.png")


func type_bits() -> int:
	return 1


## update_pc_proj.gml:8-29: the timeout runs in every state; at CUE1 the beam falls apart,
## still flying.
func _step_life() -> bool:
	life -= 1
	if life == 0 and not _spent:
		_spent = true
		_disint = DISINTEGRATE
		return false
	return true


func _sprite() -> Texture2D:
	return _tex
