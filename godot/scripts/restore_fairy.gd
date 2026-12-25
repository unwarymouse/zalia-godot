class_name RestoreFairy
extends Node2D
## The heal fairy (GM obj 199 ReFaA "RestoreFairy") of the palaces and of the
## overworld fairy encounters (place_encounter). Hovers with the
## GM bob wave; on PC touch, locks the player and gradually refills hearts,
## then despawns. Sources (read 2026-07-05):
##   RestoreFairy_init2 — sprites dl_Fairy_SPRITES [665,666], PI_MOB_ORG.
##   RestoreFairy_udp   — bob: v=(counter&56)>>3; yoff = v<4 ? (v&3)+1
##                        : (v&3)^3, +8; sprite alternates every 4 frames.
##   RestoreFairy_update — "_Fairy_Greeting" once when on camera; touch ->
##                        pc_lock full + StatRestore_timer_hp; while
##                        restoring, the PC flash is kept alive; done ->
##                        pc_lock 0, despawn.
##   update_stat_restore — +2 hp every ODD counter frame, "_CursorSpellMenu"
##                        chime while active, stop at max.
## Always-bright family (GO_pal_qual_lit) — matters when dark rooms land.

enum Sub { IDLE, RSTR }

var sub_state: int = Sub.IDLE
var counter := 0
var greeting_played := false
var _lock_ref: Player = null
var spawn_i := -1               # her spawn row; -1 = made by an encounter
var room := ""

static var _tex: Array = []


func _ready() -> void:
	if _tex.is_empty():
		_tex = [load("res://assets/items/spr_FairyA_0.png"),
			load("res://assets/items/spr_FairyB_0.png")]
	material = Palette.mob_material("ORG", GameObj.dungeon_scene)


func place_px(px: int, py: int) -> void:
	position = Vector2(px, py)


## Encounter rooms: go_spawn_priorities.gml:138-144 puts it at x = rm_w_;
## RestoreFairy_init2.gml:10-17 at 80 px above the ground found from the top of
## the lowest 32 rows. Sprite origin (4,8), so xl = rm_w_ - 4.
func place_encounter(sol: PackedInt32Array, w: int, h: int) -> void:
	var x := (w << 3) >> 1
	var y := (h - 32) << 3
	place_px(x - 4, GameObj.get_ground_y(sol, w, h, x, y, 1, y + 224) - 80)


func tick(player: Player) -> void:
	counter += 1
	queue_redraw()
	if player == null:
		return
	if not greeting_played and GmView.ocs_h1(   # RestoreFairy_update.gml:1
			GmView.ocs(int(position.x) + 4, int(position.y) + 8, 8, 16)):
		greeting_played = true
		GameAudio.play("_Fairy_Greeting", self)
	match sub_state:
		Sub.IDLE:
			# BodyHB row 3 (GO_set_prop_values "ReFaA01_BodyHB")
			var hb := CombatData.body_hb(3)
			var me := Rect2(position.x + hb[0], position.y + hb[1], hb[2], hb[3])
			# GOB_body_collide_pc_body_1a.gml:5: her slot's alternate frame
			if SpinTrap.can_collide_this_frame(int(get_meta("update_idx", -1))) \
					and me.intersects(player.body_box()):
				sub_state = Sub.RSTR
				player.pc_lock = true          # RestoreFairy_update.gml:14 full lock
				Player.restore_timer_hp = Player.HP_MAX
				_lock_ref = player
		Sub.RSTR:
			# RestoreFairy_update.gml:18-21 SpellFlash_PC_timer = timer | 16: the
			# count runs 31..16 over and over, so his tint keeps cycling
			player.spell_flash_timer |= 16
			# Player.update_stat_restore fills the hearts (g_Step_A2.gml:8)
			if Player.restore_timer_hp == 0:
				player.pc_lock = false         # :22-26; the flash runs out by itself
				# state 0 without GOB_despawn: her row is used up until the area starts anew
				if spawn_i >= 0 and get_parent().has_method("record_kill"):
					get_parent().record_kill(spawn_i, 2, room)
				queue_free()


func _exit_tree() -> void:
	# never leave the player locked if the room unloads mid-restore
	if _lock_ref != null and is_instance_valid(_lock_ref) and sub_state == Sub.RSTR:
		_lock_ref.pc_lock = false


func _draw() -> void:
	# GM bob: 8 frames per step over a 64-frame wave 1,2,3,4,3,2,1,0 (+8);
	# drawn relative to the spawn point, sprite alternating every 4 frames.
	# RestoreFairy_udp: bob + wing ride g.counter1 (was the instance counter;
	# mask un-flattened, session 30)
	var v := (GameObj.gcounter1 & 56) >> 3
	var yoff := (v & 3) + 1 if v < 4 else (v & 3) ^ 3
	var t: Texture2D = _tex[sign(GameObj.gcounter1 & 4)]
	if t != null:
		# drawY = y + draw_yoff (update_draw_xy.gml) with y = yt + 8, draw_yoff =
		# yoff + 8 (RestoreFairy_udp.gml:11) and sprite origin y 8
		draw_texture(t, Vector2(0, yoff + 8))
