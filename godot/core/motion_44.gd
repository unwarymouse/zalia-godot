class_name Motion44
extends RefCounted
## The GM 4.4 signed-byte motion state (ARCHITECTURE.md §III component,
## migration step 6a). Owns the velocity bytes and their sub-pixel
## accumulators; steps through the FixedMath kernel. GameObj owns one and
## forwards its hspd/vspd properties here, so every legacy call site keeps
## byte-exact behavior while the state lives in a component.
##
## Conventions (GM updateX/updateY/updateY2):
##  - hspd/vspd are bytes; bit 7 = sign; value/16 = px per frame (4.4).
##  - step_x/step_y return the WHOLE-pixel change; the caller moves the body
##    (position stays owner-side -- this component is velocity only).
##  - step_y_whole is the PC's updateY2: whole-px vspd plus the fractional
##    gravity accumulator (vspd_grav) with terminal-velocity clamp.

var hspd := 0        # signed byte; /16 px per frame
var hspd_sub := 0    # sub-pixel accumulator (0..255)
var vspd := 0
var vspd_sub := 0
var vspd_grav := 0   # updateY2 fractional gravity accumulator


## updateX: 4.4 step; returns whole px moved and keeps the sub remainder.
func step_x() -> int:
	if hspd == 0:
		return 0
	var r := FixedMath.step_44(hspd, hspd_sub)
	hspd_sub = r[1]
	return r[0]


## updateY (GO vertical): same 4.4 step on vspd.
func step_y() -> int:
	if vspd == 0:
		return 0
	var r := FixedMath.step_44(vspd, vspd_sub)
	vspd_sub = r[1]
	return r[0]


## updateY2 (PC): whole-pixel vspd, fractional gravity accumulator, terminal
## clamp. Returns the px moved this frame.
func step_y_whole(grav_add: int, term_vel: int) -> int:
	var dy := FixedMath.byte_to_int(vspd)
	vspd_grav += grav_add
	vspd += 1 if vspd_grav > 255 else 0
	vspd_grav &= 255
	vspd &= 255
	if vspd < 128 and vspd >= term_vel:
		vspd_grav = 0
	return dy
