class_name OWMonster
extends Node2D
## Roaming overworld encounter blob (GM Overworld_enc_inst_update, VER 2).
## Spawned by Main's spawn pass (Overworld_enc_spawn_update port) from the
## 4x4 type table; moves 1px/frame on a single committed axis, re-aimed every
## 16 frames: home toward the PC on the dominant axis unless FAR on both axes
## (> 2 cells) -> RandomOG single-axis wander; fairies never home. Touch = a
## 10x16 rect centred on the PC (ENC_TRIG_HB_W/H). Life is the biome
## _EncounterInstance_Duration in slow-ticks (Main decrements every 21 frames
## -- GM update_game_timers timer_b cadence). Blobs are world-space (GM's
## +move_x/move_y is scroll compensation for its screen-space draw) and float
## over any terrain.

const CATCH_W := 10           # ENC_TRIG_HB_W (total width, PC-centred)
const CATCH_H := 16           # ENC_TRIG_HB_H

var pos := Vector2.ZERO
var strong := false
var fairy := false            # ENC_FARY: a friendly blob (heals on touch)
var life := 0                 # slow-ticks remaining (biome duration units)
var slot := 0                 # dg_enc_inst slot: RandomOG list index = 1+slot
var dir_x := 0                # committed heading (GM cols 3/4)
var dir_y := 0

static var _tex := {}


static func make(strong_kind: bool) -> OWMonster:
	var m := OWMonster.new()
	m.strong = strong_kind
	if _tex.is_empty():
		for n in ["1_1a", "1_1b", "2_1a", "2_1b"]:
			_tex[n] = load("res://assets/enemies/spr_OW_enc_char_%s_0.png" % n)
	return m


## `frame` = g.counter1. The homing target is ow_pc_xy = Link's CENTRE
## (Overworld_enc_inst_update:12-13), like the catch box. Returns true when
## it caught the player. `used_random` is reported for the escape-valve pass.
## BAIT (enc_inst_update:41-45 + the VER-2 gate :143-148): while the meat is
## down every blob's shared target becomes `bait_target` (the meat tile,
## BAIT_ow_x/y = its centre) and the far-both-axes
## random-wander escape is DISABLED — non-fairy blobs always home on the
## dominant axis toward the meat. Fairies never home either way (:129).
var used_random := false

func tick_blob(pl: OWPlayer, frame: int, bait_active := false,
		bait_target := Vector2.INF) -> bool:
	used_random = false
	if pl != null and (frame & 15) == 0:
		dir_x = 0
		dir_y = 0
		var use_rand := true
		var dx := 0
		var dy := 0
		if not fairy and frame >= 64:
			var t := bait_target if (bait_active and bait_target != Vector2.INF) \
				else pl.pos + Vector2(8, 8)
			use_rand = false
			dx = int(t.x) - int(pos.x)
			dy = int(t.y) - int(pos.y)
			if not bait_active and absi(dx) > 32 and absi(dy) > 32:
				use_rand = true                   # _DIST = 2 << SHIFT; VER-2
												  # wander only when !BAIT_timer
		if use_rand:
			# GM: val = dl_RandomOG[1 + slot]; bit 4 -> y-axis; < 128 -> +1
			var v := GmRandom.byte(1 + slot)
			if (v & 4) == 0:
				dir_x = 1 if v < 128 else -1
			else:
				dir_y = 1 if v < 128 else -1
			used_random = true
		elif absi(dx) >= absi(dy):
			dir_x = 1 if dx > 0 else -1           # sign_: never 0
		else:
			dir_y = 1 if dy > 0 else -1
	pos += Vector2(dir_x, dir_y)                  # 1 px/frame, integer
	position = pos
	queue_redraw()
	if pl == null:
		return false
	# pointInRect(x, y, pc - w/2, pc - h/2, w, h): blob POINT in a PC-centred box
	var px := int(pl.pos.x) + 8
	var py := int(pl.pos.y) + 8
	return int(pos.x) >= px - (CATCH_W >> 1) and int(pos.x) < px + (CATCH_W >> 1) \
		and int(pos.y) >= py - (CATCH_H >> 1) and int(pos.y) < py + (CATCH_H >> 1)


## Escape valve (enc_inst_update:214-236): flip this blob's heading AWAY from
## the PC (undo this frame's step, re-sign both axes outward, re-step).
func flip_away(pl: OWPlayer) -> void:
	pos -= Vector2(dir_x, dir_y)
	if dir_x != 0:
		dir_x = absi(dir_x) * (1 if pl.pos.x + 8 < pos.x else -1)
	if dir_y != 0:
		dir_y = absi(dir_y) * (1 if pl.pos.y + 8 < pos.y else -1)
	pos += Vector2(dir_x, dir_y)
	position = pos


func _draw() -> void:
	var grp := "2" if strong else "1"
	# Overworld_Draw.gml:112 dg_ENC_SPR[idx, sign(g.counter1 & 8)]
	var frame := "1b" if (GameObj.gcounter1 & 8) else "1a"
	# pos is the blob's CENTRE point (GM inst x/y -- the 10x16 catch box treats
	# it as a point), so the 16px art draws back-offset
	var t: Texture2D = _tex.get(grp + "_" + frame)
	if t == null:
		draw_rect(Rect2(-8, -8, 16, 16), Color(0.8, 0.2, 0.8))
		return
	if fairy:
		draw_texture(t, Vector2(-8, -8), Color(0.6, 1.0, 0.7))  # friendly blob
	else:
		draw_texture(t, Vector2(-8, -8))
