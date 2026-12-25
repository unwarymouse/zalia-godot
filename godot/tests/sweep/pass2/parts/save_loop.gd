extends SceneTree
## Part of save_kill.ps1. The program ends itself the hard way (OS.kill of its own process from a second thread, no
## clean-up of any kind) KILL_MS after the work has begun. MODE=loop: saves without a pause until then.
## MODE=register: makes a randomizer file as the file select does. MODE=check: what a player finds afterwards.
var _killer := Thread.new()
const SB := preload("res://tests/service_boot.gd")


func _init() -> void:
	_go.call_deferred()


func ready_now() -> void:
	var f := FileAccess.open("user://ready", FileAccess.WRITE)
	f.store_string("x")
	f.close()
	_killer.start(func() -> void:
		OS.delay_msec(int(OS.get_environment("KILL_MS")))
		OS.kill(OS.get_process_id()))


func _go() -> void:
	SB.install(get_root())
	SaveGame.current_slot = 1
	match OS.get_environment("MODE"):
		"loop":
			SaveGame.register_slot(1, "HERO    ", 1, {}, {1: 5, 2: 7})
			SaveGame.load_save()
			for i in 300:
				SaveGame.consumed["_Room_%d" % i] = [1, 2, 3]
			Player.xp = 1000
			SaveGame.save("WestA_000")
			ready_now()
			while true:
				Player.xp = 1000 + (Player.xp - 999) % 8000
				SaveGame.save("WestA_000")
		"register":
			var setts := RandoGen.debug_lane_settings()
			ready_now()
			# all of FileSelect._register_file: the world first, the slot last
			SaveGame.register_slot(1, "HERO    ", 1, setts, {1: 5, 2: 5 ^ 0xFFFFFFFF}, true)
			while true:
				OS.delay_msec(20)
		"check":
			var c := SaveGame.read_slot_card(1)
			var r := SaveGame.load_save()
			print("SWEEP_KILL ready=%s created=%s name=%s ret=%s xp=%d rando=%s items_moved=%d files=%s" % [FileAccess.file_exists("user://ready"),
				c.created, c.name.strip_edges(), r, Player.xp, c.get("rando"), RandoData.spawn_item_override.size(),
				Array(DirAccess.get_files_at("user://")).filter(func(f): return f.begins_with("save")).map(func(f): return "%s:%d" % [f, FileAccess.get_file_as_bytes("user://" + f).size()])])
	quit()
