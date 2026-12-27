class_name PadService
extends Node
## Pad — the NES-pad input service (autoload). Migration step 1: a facade
## over the GameInput statics so call sites can move off the global without
## behavior change; the state itself migrates here in a later step.
## (Named Pad: "Input" would shadow Godot's built-in singleton.)


func _init() -> void:
	Svc.pad = self
	AndroidPads.mend()

const R := GameInput.R
const L := GameInput.L
const D := GameInput.D
const U := GameInput.U
const B := GameInput.B
const A := GameInput.A

var held: int:
	get: return GameInput.held
	set(v): GameInput.held = v

var pressed: int:
	get: return GameInput.pressed
	set(v): GameInput.pressed = v

var released: int:
	get: return GameInput.released
	set(v): GameInput.released = v

var jump_held: bool:
	get: return GameInput.jump_held
	set(v): GameInput.jump_held = v

var jump_pressed: bool:
	get: return GameInput.jump_pressed
	set(v): GameInput.jump_pressed = v

var jump_released: bool:
	get: return GameInput.jump_released
	set(v): GameInput.jump_released = v

var attack_held: bool:
	get: return GameInput.attack_held
	set(v): GameInput.attack_held = v

var attack_pressed: bool:
	get: return GameInput.attack_pressed
	set(v): GameInput.attack_pressed = v

var force_held: int:
	get: return GameInput.force_held
	set(v): GameInput.force_held = v


func poll() -> void:
	GameInput.poll()
