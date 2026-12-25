class_name EventsService
extends Node
## Events — the enumerated cross-system signal bus (ARCHITECTURE.md §III.3).
## Signals carry OUTCOMES for decoupled listeners (audio, FX, save, UI);
## gameplay resolution itself stays synchronous for probe-determinism.
## Autoload name: Events. Under `-s` probes, install via tests/service_boot.gd.

func _init() -> void:
	Svc.events = self


## A combatant died (respawn_class routes kill-memory; see §I.6).
signal combatant_died(spawn_idx: int, respawn_class: int)
## Room/area flow.
signal room_entered(area: String, scene: String)
signal room_exited(scene: String)
## Player verbs.
signal player_landed()
signal player_jumped()
signal player_stabbed(stance: int)
## Combat outcomes.
signal sword_clanked(at: Vector2i)
## Boss chain.
signal boss_defeated(boss_id: String)
## World.
signal block_broken(cell: Vector2i)
