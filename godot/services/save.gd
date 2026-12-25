class_name SaveService
extends Node
## Save — persistence service (autoload). Step-1 facade over the SaveGame
## statics; the GM-schema expansion (ARCHITECTURE.md §I.11 SDNAME fields)
## lands here in a later step.


func _init() -> void:
	Svc.save = self

var consumed: Dictionary:
	get: return SaveGame.consumed
	set(v): SaveGame.consumed = v


func mark_consumed(scene: String, spawn_i: int) -> void:
	SaveGame.mark_consumed(scene, spawn_i)


func is_consumed(scene: String, spawn_i: int) -> bool:
	return SaveGame.is_consumed(scene, spawn_i)


## Explored map pages (GM f.dm_explored — feeds the pause-map dungeon branch).
func mark_explored(scene: String, page: int) -> void:
	SaveGame.mark_explored(scene, page)


func is_explored(scene: String, page: int) -> bool:
	return SaveGame.is_explored(scene, page)


func save_run(scene: String) -> bool:
	return SaveGame.save(scene)


## Returns the saved scene name, or "" when no save exists.
func load_run() -> String:
	return SaveGame.load_save()
