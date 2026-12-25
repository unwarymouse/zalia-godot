class_name GeeEffects
extends Object
## The GM retro-shader pipeline (Surface_Create/Step/Draw_GUI_Begin +
## ZALiA-src/shaders) — GEE_SHADER_PAGE_PLAN G1. Four full-screen effects over
## the finished application_surface: the room, the HUD, the dialogue box and
## the menus, which all draw in Draw events. Only Draw GUI objects (the
## graphics-effects editor itself, the quest timer) stay clear of them:
##   Saturation/Brightness -> Scanlines -> Bloom -> Blur (0.85-alpha overlay)
## Serial single passes, no ping-pong (Surface_Draw_GUI_Begin.gml:5-72; the
## first three copy back in place, Blur composites over the base — folded here
## into one mix() pass). Implemented as a CanvasLayer (LAYER_FX, over the
## world canvas and the menu layer, under Draw GUI) of BackBufferCopy + ColorRect
## pairs whose shaders read hint_screen_texture — the gl_compatibility path
## (WorldEnvironment/Compositor are Forward+-only).
##
## DETAIL (`RetroShaders_surface_scale` 2-4, default 2): GM resizes the
## application_surface to 480s x 270s while enabled
## (update_shaders_surf_resize.gml:1-8) so the effects run at internal
## resolution. Port: flip the window to CONTENT_SCALE_MODE_CANVAS_ITEMS while
## enabled (the canvas rasterizes at window resolution — the same "manual
## presentation mode" flip GM does via application_surface_draw_enable), and
## anchor all shader texel math to the VIRTUAL 480s x 270s grid.
##
## Defaults all GML-cited: master OFF (g_Create.gml:223-226), every effect
## STATE ON, amounts per GraphicsEffectsEditor_Create.gml (see PARAMS).
## grayscale/sepia/thermal are DEAD GM assets (zero code references) — skipped.

# ---- state (the GM globals + the GEE grids' value column) -------------------
static var enabled := false          # global.RetroShaders_enabled (ships 0)
static var scale := 2                # global.RetroShaders_surface_scale (2..4)

## The 16 persisted effect params, GM pref-key names + shipped fallbacks
## (GraphicsEffectsEditor_Create.gml:130,151,203,223,274,294,345,365-443,
## 494,514). Saved as ONE nested json blob under _Graphics_Effects_Preferences
## in exactly this order (save_game_pref.gml:45-60).
const PARAM_ORDER := ["_Brightness_State", "_BrightnessA",
	"_Saturation_State", "_SaturationA", "_Scanlines_State", "_ScanlinesA",
	"_Bloom_State", "_BloomA", "_BloomB", "_BloomC", "_BloomD", "_BloomE",
	"_BloomF", "_BloomG", "_Blur_State", "_BlurA"]
const PARAM_DEFAULTS := {
	"_Brightness_State": 1, "_BrightnessA": 0.05,
	"_Saturation_State": 1, "_SaturationA": -0.075,
	"_Scanlines_State": 1, "_ScanlinesA": 0.5,
	"_Bloom_State": 1, "_BloomA": 0.1655, "_BloomB": 0.006, "_BloomC": 0.02,
	"_BloomD": 0.013, "_BloomE": 0.44, "_BloomF": 0.51, "_BloomG": 0.16,
	"_Blur_State": 1, "_BlurA": 0.85,
}
static var p := PARAM_DEFAULTS.duplicate()

## RESTORE DEFAULTS is a BOOT SNAPSHOT, not factory constants — GM captures
## col8 = col5 at object-create time, i.e. the values loaded from prefs
## (GraphicsEffectsEditor_Create.gml:131,154). load hooks call snapshot_boot().
static var boot_snapshot := PARAM_DEFAULTS.duplicate()


static func snapshot_boot() -> void:
	boot_snapshot = p.duplicate()


## The nested `_Graphics_Effects_Preferences` blob (save_game_pref.gml:42-62):
## a json-encoded map written in PARAM_ORDER — GM-file-compatible.
static func nested_prefs() -> String:
	var m := {}
	for k in PARAM_ORDER:
		m[k] = p[k]
	return JSON.stringify(m)


static func load_nested(blob) -> void:
	p = PARAM_DEFAULTS.duplicate()
	if blob == null:
		return
	var m = JSON.parse_string(str(blob)) if blob is String else blob
	if not (m is Dictionary):
		return
	for k in PARAM_ORDER:
		if m.has(k):
			if k.ends_with("_State"):
				p[k] = 1 if int(m[k]) != 0 else 0
			else:
				p[k] = clampf(float(m[k]),
					-1.0 if k in ["_BrightnessA", "_SaturationA"] else 0.0, 1.0)


# ---- the shaders (verbatim GLSL transcriptions) -----------------------------
## shd_SaturationBrightness: RGB->HSV (branchless), ADDITIVE sat + brightness
## (u_effect_type hardcoded 1, Surface_Draw_GUI_Begin.gml:12), HSV->RGB.
## Amounts arrive pre-zeroed by ENABLE (Surface_Step.gml:115-116).
const SRC_SATBRIGHT := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float u_saturation = -0.075;
uniform float u_brightness = 0.05;
vec3 to_hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 P = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 Q = mix(vec4(P.xyw, c.r), vec4(c.r, P.yzx), step(P.x, c.r));
	float D = Q.x - min(Q.w, Q.y);
	float EPS = 0.00001;   // `E` is Godot's built-in Euler constant (redefinition error)
	return vec3(abs(Q.z + (Q.w - Q.y) / (6.0 * D + EPS)), D / (Q.x + EPS), Q.x);
}
vec3 to_rgb(vec3 c) {
	vec4 K = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 P = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
	return mix(vec3(K.x), clamp(P - K.x, 0.0, 1.0), c.y) * c.z;
}
void fragment() {
	vec4 col = texture(screen_tex, SCREEN_UV);
	vec3 hsv = to_hsv(col.rgb);
	hsv.y = clamp(hsv.y + u_saturation, 0.0, 1.0);
	hsv.z = clamp(hsv.z + u_brightness, 0.0, 1.0);
	COLOR = vec4(to_rgb(hsv), col.a);
}
"""

## shd_ScanLines01: darken every other band of u_line_height virtual rows to
## u_line_brightness. u_rows = the VIRTUAL surface height 270*s;
## u_line_height = max(1, s/2) (Surface_Step.gml:118 — real division: 1.5 at
## DETAIL 3).
const SRC_SCANLINES := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float u_rows = 540.0;
uniform float u_line_brightness = 0.5;
uniform float u_line_height = 1.0;
void fragment() {
	vec4 col = texture(screen_tex, SCREEN_UV);
	if (mod(floor(u_rows * SCREEN_UV.y), u_line_height * 2.0) < u_line_height) {
		col.rgb *= vec3(u_line_brightness);
	}
	COLOR = col;
}
"""

## shd_Bloom01: a single 48-tap gather (x -4..3, y -3..2 texels, offsets * u_a,
## weight u_g each), then a 3-way threshold on the CENTRE pixel's RED channel
## adding the component-wise-squared sum: r < u_e -> *u_b, r < u_f -> *u_c,
## else *u_d. Texel = 1/(480s), 1/(270s) (Surface_Step.gml:110-111).
const SRC_BLOOM := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float u_dist_x = 0.00104166667;
uniform float u_dist_y = 0.00185185185;
uniform float u_a = 0.1655;
uniform float u_b = 0.006;
uniform float u_c = 0.02;
uniform float u_d = 0.013;
uniform float u_e = 0.44;
uniform float u_f = 0.51;
uniform float u_g = 0.16;
void fragment() {
	vec4 s = vec4(0.0);
	for (int x = -4; x <= 3; x++) {
		for (int y = -3; y <= 2; y++) {
			s += texture(screen_tex, SCREEN_UV
				+ vec2(u_dist_x * float(x), u_dist_y * float(y)) * u_a) * u_g;
		}
	}
	vec4 base = texture(screen_tex, SCREEN_UV);
	if (base.r < u_e) {
		COLOR = s * s * u_b + base;
	} else if (base.r < u_f) {
		COLOR = s * s * u_c + base;
	} else {
		COLOR = s * s * u_d + base;
	}
}
"""

## shd_Blur01: 9-tap box (centre + 8 neighbours at 1 texel) / 9. GM blits the
## base then draws the blurred copy at alpha = Blur_EDIT
## (Surface_Draw_GUI_Begin.gml:69-72) — folded into one mix().
const SRC_BLUR := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 u_texel = vec2(0.00104166667, 0.00185185185);
uniform float u_alpha = 0.85;
void fragment() {
	vec4 c = texture(screen_tex, SCREEN_UV);
	vec4 b = c;
	b += texture(screen_tex, SCREEN_UV + vec2(u_texel.x, 0.0));
	b += texture(screen_tex, SCREEN_UV + vec2(-u_texel.x, 0.0));
	b += texture(screen_tex, SCREEN_UV + vec2(0.0, u_texel.y));
	b += texture(screen_tex, SCREEN_UV + vec2(0.0, -u_texel.y));
	b += texture(screen_tex, SCREEN_UV + vec2(u_texel.x, -u_texel.y));
	b += texture(screen_tex, SCREEN_UV + vec2(-u_texel.x, u_texel.y));
	b += texture(screen_tex, SCREEN_UV + vec2(u_texel.x, u_texel.y));
	b += texture(screen_tex, SCREEN_UV + vec2(-u_texel.x, -u_texel.y));
	b /= 9.0;
	COLOR = mix(c, b, u_alpha);
}
"""

# ---- the FX layer -----------------------------------------------------------
const PASS_ORDER := ["satbright", "scanlines", "bloom", "blur"]
## CanvasLayer order of GM's draw phases: world canvas 0 (HUD included) < the
## menus' Draw events < Draw GUI Begin (these passes) < Draw GUI.
const LAYER_SURFACE_UI := RenderLayers.CL_SURFACE_UI
const LAYER_FX := RenderLayers.CL_FX
const LAYER_DRAW_GUI := RenderLayers.CL_UI
static var _fx: CanvasLayer = null
static var _mats := {}       # pass name -> ShaderMaterial
static var _rects := {}      # pass name -> ColorRect


static func _make_mat(src: String) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = src
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


## Build the FX CanvasLayer under `mn`. One BackBufferCopy +
## ColorRect pair per pass, in the GM serial order — each BackBufferCopy
## re-snapshots the previous pass's output for the next hint_screen_texture
## read.
static func build(mn: Node) -> void:
	if _fx != null and is_instance_valid(_fx):
		return
	_mats = {"satbright": _make_mat(SRC_SATBRIGHT),
		"scanlines": _make_mat(SRC_SCANLINES),
		"bloom": _make_mat(SRC_BLOOM), "blur": _make_mat(SRC_BLUR)}
	_rects = {}
	_fx = CanvasLayer.new()
	_fx.layer = LAYER_FX
	_fx.name = "FX"
	for pn in PASS_ORDER:
		var bb := BackBufferCopy.new()
		bb.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
		_fx.add_child(bb)
		var cr := ColorRect.new()
		cr.material = _mats[pn]
		cr.color = Color.WHITE
		cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cr.position = Vector2.ZERO
		cr.size = Vector2(480, 270)
		cr.visible = false
		_fx.add_child(cr)
		_rects[pn] = cr
	mn.add_child(_fx)


## Push state -> pass visibilities + uniforms + the presentation-mode flip.
## Called from OptionsMenu.apply_prefs (boot + every GEE edit) — the GM
## equivalents are the per-edit update_shaders_surf_resize +
## application_surface_draw_enable calls.
static func apply(mn: Node) -> void:
	scale = clampi(scale, 2, 4)
	var sw := 480.0 * scale            # the virtual surface (480s x 270s)
	var sh := 270.0 * scale
	if not _mats.is_empty():
		var sat_on := int(p["_Saturation_State"]) > 0
		var brt_on := int(p["_Brightness_State"]) > 0
		var m: ShaderMaterial = _mats["satbright"]
		# amounts pre-zeroed by their ENABLE cells (Surface_Step.gml:115-116)
		m.set_shader_parameter("u_saturation",
			float(p["_SaturationA"]) * (1.0 if sat_on else 0.0))
		m.set_shader_parameter("u_brightness",
			float(p["_BrightnessA"]) * (1.0 if brt_on else 0.0))
		m = _mats["scanlines"]
		m.set_shader_parameter("u_rows", sh)
		m.set_shader_parameter("u_line_brightness", float(p["_ScanlinesA"]))
		# max(1, s/2) with GM real division (Surface_Step.gml:118)
		m.set_shader_parameter("u_line_height", maxf(1.0, scale / 2.0))
		m = _mats["bloom"]
		m.set_shader_parameter("u_dist_x", 1.0 / sw)
		m.set_shader_parameter("u_dist_y", 1.0 / sh)
		for u in ["a", "b", "c", "d", "e", "f", "g"]:
			m.set_shader_parameter("u_" + u, float(p["_Bloom" + u.to_upper()]))
		m = _mats["blur"]
		m.set_shader_parameter("u_texel", Vector2(1.0 / sw, 1.0 / sh))
		m.set_shader_parameter("u_alpha", float(p["_BlurA"]))
	if not _rects.is_empty():
		_rects["satbright"].visible = enabled \
			and (int(p["_Saturation_State"]) > 0 or int(p["_Brightness_State"]) > 0)
		_rects["scanlines"].visible = enabled and int(p["_Scanlines_State"]) > 0
		_rects["bloom"].visible = enabled and int(p["_Bloom_State"]) > 0
		_rects["blur"].visible = enabled and int(p["_Blur_State"]) > 0
	# the DETAIL presentation flip (GM application_surface_draw_enable +
	# update_shaders_surf_resize): canvas_items rasterizes at window res so
	# the 480s x 270s virtual grid is representable; viewport+integer when off
	if mn != null and DisplayServer.get_name() != "headless":
		var win := mn.get_window()
		if win != null:
			win.content_scale_mode = \
				Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if enabled \
				else Window.CONTENT_SCALE_MODE_VIEWPORT
