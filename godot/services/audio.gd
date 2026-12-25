class_name AudioService
extends Node
## Audio — SFX/music service (autoload). Step-1 facade over the GameAudio
## statics; being an in-tree node, it also serves as the stream-player host,
## so call sites no longer need to pass one.


func _init() -> void:
	Svc.audio = self

func play(theme: String) -> void:
	GameAudio.play(theme, self)

## Retrigger keepalive (GM `if (!audio_is_playing) aud_play_sound`) — call every
## frame the loop should live (boomerang whirl / fairy fly / low-HP beep).
func keepalive(theme: String) -> bool:
	return GameAudio.keepalive(theme, self)

## Per-frame fire-crackle request (GM aud_play_fire); serviced by fire_tick().
func fire_request(vol := -1.0) -> void:
	GameAudio.fire_request(vol)

func fire_tick() -> void:
	GameAudio.fire_tick(self)

func low_hp_tick(hp: int, ending := false) -> void:
	GameAudio.low_hp_tick(hp, self, ending)
