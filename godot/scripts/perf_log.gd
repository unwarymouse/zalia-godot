extends Node
## How fast the game runs, one line in the log every five seconds (a phone writes it by itself, elsewhere: --perf).
## PERF frames and game steps in a second, the longest wait between two frames, the frames that came late (over 25 ms),
## and how long the scripts took for one step of the 16.7 ms there are: on average, and at most.

const EVERY := 5.0


class Mark extends Node:
	## Runs before (or after) everything else and calls back
	var step: Callable
	var frame: Callable

	func _physics_process(_d: float) -> void:
		step.call()

	func _process(_d: float) -> void:
		frame.call()


var _from := 0          # when this window of five seconds began
var _last := 0
var _frames := 0
var _steps := 0
var _worst := 0
var _late := 0
var _t_step := 0
var _t_frame := 0
var _work := 0
var _step_max := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_mark(-1000000, func() -> void: _t_step = Time.get_ticks_usec(), func() -> void: _t_frame = Time.get_ticks_usec())
	_mark(1000000, _step_end, _frame_end)


func _mark(prio: int, step: Callable, frame: Callable) -> void:
	var m := Mark.new()
	m.step = step
	m.frame = frame
	m.process_priority = prio
	m.process_physics_priority = prio
	add_child(m)


func _step_end() -> void:
	var d := Time.get_ticks_usec() - _t_step
	_steps += 1
	_work += d
	_step_max = maxi(_step_max, d)


func _frame_end() -> void:
	var now := Time.get_ticks_usec()
	_work += now - _t_frame
	if _last > 0:
		_frames += 1
		_worst = maxi(_worst, now - _last)
		_late += int(now - _last > 25000)
	else:
		_from = now
	_last = now
	var t := (now - _from) / 1e6
	if t < EVERY:
		return
	print("PERF fps=%.1f steps=%.1f worst=%.1fms late=%d scripts=%.1fms step_max=%.1fms draws=%d" % [_frames / t, _steps / t,
		_worst / 1000.0, _late, _work / 1000.0 / maxi(1, _steps), _step_max / 1000.0,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	_from = now
	_frames = 0
	_steps = 0
	_worst = 0
	_late = 0
	_work = 0
	_step_max = 0
