var _UserPref_dm = -1;
var _UserPref_FILE_NAME = "UserPreferences.txt";
if (file_exists(_UserPref_FILE_NAME))
{
    var _UserPref_FILE = file_text_open_read(working_directory + _UserPref_FILE_NAME);
    var _encoded = file_text_read_string(_UserPref_FILE);
    file_text_close(_UserPref_FILE);
    var _dm_FILE = json_decode(_encoded);
    if (_dm_FILE != -1)
    {
        global.RetroShaders_enabled = val(ds_map_find_value(_dm_FILE, "_Retro_Shaders_Enabled"), global.RetroShaders_enabled);
        global.RetroShaders_surface_scale = val(ds_map_find_value(_dm_FILE, "_Retro_Shaders_Surface_Scale"), global.RetroShaders_surface_scale);
        global.application_surface_draw_enable_state = !global.RetroShaders_enabled;
        application_surface_draw_enable(global.application_surface_draw_enable_state);
        update_shaders_surf_resize();
        _encoded = ds_map_find_value(_dm_FILE, "_Graphics_Effects_Preferences");
        if (!is_undefined(_encoded))
        {
            _UserPref_dm = json_decode(_encoded);
        }
        ds_map_destroy(_dm_FILE);
        _dm_FILE = undefined;
    }
}
if (!file_exists(_UserPref_FILE_NAME) || _UserPref_dm == -1)
{
    if (_UserPref_dm == -1)
    {
        _UserPref_dm = ds_map_create();
    }
}
Font1_SPRITE = 652;
var _Font1_W = sprite_get_width(Font1_SPRITE);
var _Font1_H = sprite_get_height(Font1_SPRITE);
LEADING1 = 6;
var _DIST1 = _Font1_H;
_DIST1 += LEADING1;
var _DIST2 = _Font1_W << 1;
var _dg_HEIGHT = 12;
dm = ds_map_create();
dg_menu = ds_grid_create(0, 0);
dg_menu_idx = -1;
PI_MENU1 = global.PI_GUI1;
PI_DARK1 = global.PI_GUI2;
var _a = -1;
state_CLOSED = ++_a;
state_OPEN_INIT = ++_a;
state_OPEN = ++_a;
state = state_CLOSED;
gui_state_at_sess_start = g.gui_state;
XL0 = 16;
XL1 = XL0 + _DIST2;
XL2 = XL1 + _DIST2;
YT0 = 40;
var _values_xl = 0;
var _y1 = YT0;
var _y = _y1;
var _x1 = XL0;
var _x = _x1;
var _font_sprite = Font1_SPRITE;
var _b = -1;
menu_focus_Main = ++_b;
ds_grid_clear(dg_menu, 0);
ds_grid_resize(dg_menu, 0, _dg_HEIGHT);
dg_menu_idx = -1;
Main_ENABLE = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "EFFECTS STATE", 1, global.RetroShaders_enabled, 0, 1);
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
if (ds_grid_get(dg_menu, dg_menu_idx, 5))
{
    ds_grid_set(dg_menu, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 10, "OFF");
}
Main_DETAIL = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "DETAIL", -1, global.RetroShaders_surface_scale, 2, 4);
ds_grid_set(dg_menu, dg_menu_idx, 10, string(ds_grid_get(dg_menu, dg_menu_idx, 5)) + "X");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_BRIGHTNESS = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "BRIGHTNESS");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_SATURATION = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "SATURATION");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_SCANLINES = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "SCANLINES");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_BLOOM = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "BLOOM");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_BLUR = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "BLUR");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_DEFAULT = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "RESTORE ALL DEFAULTS");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_BACK = dg_menu_idx + 1;
GraphicsEffectsEditor_Create_1(_x, _y, "CLOSE");
_y += (sprite_get_height(ds_grid_get(dg_menu, dg_menu_idx, 3)) + LEADING1);
Main_cursor = 0;
var _i = ds_grid_width(dg_menu) - 1;
while (_i >= 0)
{
    _x = ds_grid_get(dg_menu, _i, 0);
    _x += (string_length(ds_grid_get(dg_menu, _i, 2)) * sprite_get_width(ds_grid_get(dg_menu, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
dg_Main = ds_grid_create(0, 0);
ds_grid_copy(dg_Main, dg_menu);
ds_grid_clear(dg_menu, 0);
ds_grid_resize(dg_menu, 0, 0);
dg_menu_idx = -1;
_x1 = XL1;
_x = _x1;
_font_sprite = Font1_SPRITE;
menu_focus_Brightness = ++_b;
ds_grid_set(dg_Main, Main_BRIGHTNESS, 9, _b);
dg_Brightness = ds_grid_create(0, _dg_HEIGHT);
dg_menu_idx = -1;
Brightness_ENABLE = ++dg_menu_idx;
ds_grid_resize(dg_Brightness, dg_menu_idx + 1, ds_grid_height(dg_Brightness));
ds_grid_set(dg_Brightness, dg_menu_idx, 0, _x);
ds_grid_set(dg_Brightness, dg_menu_idx, 1, _y);
ds_grid_set(dg_Brightness, dg_menu_idx, 2, "STATE");
ds_grid_set(dg_Brightness, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Brightness, dg_menu_idx, 4, 1);
ds_grid_set(dg_Brightness, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Brightness_State"), 1));
ds_grid_set(dg_Brightness, dg_menu_idx, 8, ds_grid_get(dg_Brightness, dg_menu_idx, 5));
ds_grid_set(dg_Brightness, dg_menu_idx, 9, menu_focus_Brightness);
if (ds_grid_get(dg_Brightness, dg_menu_idx, 5))
{
    ds_grid_set(dg_Brightness, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_Brightness, dg_menu_idx, 10, "OFF");
}
ds_grid_set(dg_Main, Main_BRIGHTNESS, 5, ds_grid_get(dg_Brightness, dg_menu_idx, 5));
ds_grid_set(dg_Main, Main_BRIGHTNESS, 10, ds_grid_get(dg_Brightness, dg_menu_idx, 10));
_y += (sprite_get_height(ds_grid_get(dg_Brightness, dg_menu_idx, 3)) + LEADING1);
Brightness_EDIT = ++dg_menu_idx;
ds_grid_resize(dg_Brightness, dg_menu_idx + 1, ds_grid_height(dg_Brightness));
ds_grid_set(dg_Brightness, dg_menu_idx, 0, _x);
ds_grid_set(dg_Brightness, dg_menu_idx, 1, _y);
ds_grid_set(dg_Brightness, dg_menu_idx, 2, "EDIT");
ds_grid_set(dg_Brightness, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Brightness, dg_menu_idx, 4, 1);
ds_grid_set(dg_Brightness, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_BrightnessA"), 0.05));
ds_grid_set(dg_Brightness, dg_menu_idx, 6, -1);
ds_grid_set(dg_Brightness, dg_menu_idx, 7, 1);
ds_grid_set(dg_Brightness, dg_menu_idx, 8, ds_grid_get(dg_Brightness, dg_menu_idx, 5));
ds_grid_set(dg_Brightness, dg_menu_idx, 9, menu_focus_Brightness);
ds_grid_set(dg_Brightness, dg_menu_idx, 10, string_format(ds_grid_get(dg_Brightness, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Brightness, dg_menu_idx, 3)) + LEADING1);
Brightness_DEFAULT = ++dg_menu_idx;
ds_grid_resize(dg_Brightness, dg_menu_idx + 1, ds_grid_height(dg_Brightness));
ds_grid_set(dg_Brightness, dg_menu_idx, 0, _x);
ds_grid_set(dg_Brightness, dg_menu_idx, 1, _y);
ds_grid_set(dg_Brightness, dg_menu_idx, 2, "RESTORE DEFAULTS");
ds_grid_set(dg_Brightness, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Brightness, dg_menu_idx, 4, 1);
ds_grid_set(dg_Brightness, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Brightness, dg_menu_idx, 3)) + LEADING1);
Brightness_BACK = ++dg_menu_idx;
ds_grid_resize(dg_Brightness, dg_menu_idx + 1, ds_grid_height(dg_Brightness));
ds_grid_set(dg_Brightness, dg_menu_idx, 0, _x);
ds_grid_set(dg_Brightness, dg_menu_idx, 1, _y);
ds_grid_set(dg_Brightness, dg_menu_idx, 2, "BACK");
ds_grid_set(dg_Brightness, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Brightness, dg_menu_idx, 4, 1);
ds_grid_set(dg_Brightness, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Brightness, dg_menu_idx, 3)) + LEADING1);
Brightness_cursor = 0;
_i = ds_grid_width(dg_Brightness) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Brightness, _i, 11))
    {
        ds_grid_set(dg_Brightness, _i, 11, PI_MENU1);
    }
    _x = ds_grid_get(dg_Brightness, _i, 0);
    _x += (string_length(ds_grid_get(dg_Brightness, _i, 2)) * sprite_get_width(ds_grid_get(dg_Brightness, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
_x1 = XL1;
_x = _x1;
_font_sprite = Font1_SPRITE;
menu_focus_Saturation = ++_b;
ds_grid_set(dg_Main, Main_SATURATION, 9, _b);
dg_Saturation = ds_grid_create(0, _dg_HEIGHT);
dg_menu_idx = -1;
Saturation_ENABLE = ++dg_menu_idx;
ds_grid_resize(dg_Saturation, dg_menu_idx + 1, ds_grid_height(dg_Saturation));
ds_grid_set(dg_Saturation, dg_menu_idx, 0, _x);
ds_grid_set(dg_Saturation, dg_menu_idx, 1, _y);
ds_grid_set(dg_Saturation, dg_menu_idx, 2, "STATE");
ds_grid_set(dg_Saturation, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Saturation, dg_menu_idx, 4, 1);
ds_grid_set(dg_Saturation, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Saturation_State"), 1));
ds_grid_set(dg_Saturation, dg_menu_idx, 8, ds_grid_get(dg_Saturation, dg_menu_idx, 5));
if (ds_grid_get(dg_Saturation, dg_menu_idx, 5))
{
    ds_grid_set(dg_Saturation, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_Saturation, dg_menu_idx, 10, "OFF");
}
ds_grid_set(dg_Main, Main_SATURATION, 5, ds_grid_get(dg_Saturation, dg_menu_idx, 5));
ds_grid_set(dg_Main, Main_SATURATION, 10, ds_grid_get(dg_Saturation, dg_menu_idx, 10));
_y += (sprite_get_height(ds_grid_get(dg_Saturation, dg_menu_idx, 3)) + LEADING1);
Saturation_EDIT = ++dg_menu_idx;
ds_grid_resize(dg_Saturation, dg_menu_idx + 1, ds_grid_height(dg_Saturation));
ds_grid_set(dg_Saturation, dg_menu_idx, 0, _x);
ds_grid_set(dg_Saturation, dg_menu_idx, 1, _y);
ds_grid_set(dg_Saturation, dg_menu_idx, 2, "EDIT");
ds_grid_set(dg_Saturation, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Saturation, dg_menu_idx, 4, 1);
ds_grid_set(dg_Saturation, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_SaturationA"), -0.075));
ds_grid_set(dg_Saturation, dg_menu_idx, 6, -1);
ds_grid_set(dg_Saturation, dg_menu_idx, 7, 1);
ds_grid_set(dg_Saturation, dg_menu_idx, 8, ds_grid_get(dg_Saturation, dg_menu_idx, 5));
ds_grid_set(dg_Saturation, dg_menu_idx, 10, string_format(ds_grid_get(dg_Saturation, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Saturation, dg_menu_idx, 3)) + LEADING1);
Saturation_DEFAULT = ++dg_menu_idx;
ds_grid_resize(dg_Saturation, dg_menu_idx + 1, ds_grid_height(dg_Saturation));
ds_grid_set(dg_Saturation, dg_menu_idx, 0, _x);
ds_grid_set(dg_Saturation, dg_menu_idx, 1, _y);
ds_grid_set(dg_Saturation, dg_menu_idx, 2, "RESTORE DEFAULTS");
ds_grid_set(dg_Saturation, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Saturation, dg_menu_idx, 4, 1);
ds_grid_set(dg_Saturation, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Saturation, dg_menu_idx, 3)) + LEADING1);
Saturation_BACK = ++dg_menu_idx;
ds_grid_resize(dg_Saturation, dg_menu_idx + 1, ds_grid_height(dg_Saturation));
ds_grid_set(dg_Saturation, dg_menu_idx, 0, _x);
ds_grid_set(dg_Saturation, dg_menu_idx, 1, _y);
ds_grid_set(dg_Saturation, dg_menu_idx, 2, "BACK");
ds_grid_set(dg_Saturation, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Saturation, dg_menu_idx, 4, 1);
ds_grid_set(dg_Saturation, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Saturation, dg_menu_idx, 3)) + LEADING1);
Saturation_cursor = 0;
_i = ds_grid_width(dg_Saturation) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Saturation, _i, 11))
    {
        ds_grid_set(dg_Saturation, _i, 11, PI_MENU1);
    }
    _x = ds_grid_get(dg_Saturation, _i, 0);
    _x += (string_length(ds_grid_get(dg_Saturation, _i, 2)) * sprite_get_width(ds_grid_get(dg_Saturation, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
_x1 = XL1;
_x = _x1;
_font_sprite = Font1_SPRITE;
menu_focus_Scanlines = ++_b;
ds_grid_set(dg_Main, Main_SCANLINES, 9, _b);
dg_Scanlines = ds_grid_create(0, _dg_HEIGHT);
dg_menu_idx = -1;
Scanlines_ENABLE = ++dg_menu_idx;
ds_grid_resize(dg_Scanlines, dg_menu_idx + 1, ds_grid_height(dg_Scanlines));
ds_grid_set(dg_Scanlines, dg_menu_idx, 0, _x);
ds_grid_set(dg_Scanlines, dg_menu_idx, 1, _y);
ds_grid_set(dg_Scanlines, dg_menu_idx, 2, "STATE");
ds_grid_set(dg_Scanlines, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Scanlines, dg_menu_idx, 4, 1);
ds_grid_set(dg_Scanlines, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Scanlines_State"), 1));
ds_grid_set(dg_Scanlines, dg_menu_idx, 8, ds_grid_get(dg_Scanlines, dg_menu_idx, 5));
if (ds_grid_get(dg_Scanlines, dg_menu_idx, 5))
{
    ds_grid_set(dg_Scanlines, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_Scanlines, dg_menu_idx, 10, "OFF");
}
ds_grid_set(dg_Main, Main_SCANLINES, 5, ds_grid_get(dg_Scanlines, dg_menu_idx, 5));
ds_grid_set(dg_Main, Main_SCANLINES, 10, ds_grid_get(dg_Scanlines, dg_menu_idx, 10));
_y += (sprite_get_height(ds_grid_get(dg_Scanlines, dg_menu_idx, 3)) + LEADING1);
Scanlines_EDIT = ++dg_menu_idx;
ds_grid_resize(dg_Scanlines, dg_menu_idx + 1, ds_grid_height(dg_Scanlines));
ds_grid_set(dg_Scanlines, dg_menu_idx, 0, _x);
ds_grid_set(dg_Scanlines, dg_menu_idx, 1, _y);
ds_grid_set(dg_Scanlines, dg_menu_idx, 2, "EDIT");
ds_grid_set(dg_Scanlines, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Scanlines, dg_menu_idx, 4, 1);
ds_grid_set(dg_Scanlines, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_ScanlinesA"), 0.5));
ds_grid_set(dg_Scanlines, dg_menu_idx, 6, 0);
ds_grid_set(dg_Scanlines, dg_menu_idx, 7, 1);
ds_grid_set(dg_Scanlines, dg_menu_idx, 8, ds_grid_get(dg_Scanlines, dg_menu_idx, 5));
ds_grid_set(dg_Scanlines, dg_menu_idx, 10, string_format(ds_grid_get(dg_Scanlines, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Scanlines, dg_menu_idx, 3)) + LEADING1);
Scanlines_DEFAULT = ++dg_menu_idx;
ds_grid_resize(dg_Scanlines, dg_menu_idx + 1, ds_grid_height(dg_Scanlines));
ds_grid_set(dg_Scanlines, dg_menu_idx, 0, _x);
ds_grid_set(dg_Scanlines, dg_menu_idx, 1, _y);
ds_grid_set(dg_Scanlines, dg_menu_idx, 2, "RESTORE DEFAULTS");
ds_grid_set(dg_Scanlines, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Scanlines, dg_menu_idx, 4, 1);
ds_grid_set(dg_Scanlines, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Scanlines, dg_menu_idx, 3)) + LEADING1);
Scanlines_BACK = ++dg_menu_idx;
ds_grid_resize(dg_Scanlines, dg_menu_idx + 1, ds_grid_height(dg_Scanlines));
ds_grid_set(dg_Scanlines, dg_menu_idx, 0, _x);
ds_grid_set(dg_Scanlines, dg_menu_idx, 1, _y);
ds_grid_set(dg_Scanlines, dg_menu_idx, 2, "BACK");
ds_grid_set(dg_Scanlines, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Scanlines, dg_menu_idx, 4, 1);
ds_grid_set(dg_Scanlines, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Scanlines, dg_menu_idx, 3)) + LEADING1);
Scanlines_cursor = 0;
_i = ds_grid_width(dg_Scanlines) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Scanlines, _i, 11))
    {
        ds_grid_set(dg_Scanlines, _i, 11, PI_MENU1);
    }
    _x = ds_grid_get(dg_Scanlines, _i, 0);
    _x += (string_length(ds_grid_get(dg_Scanlines, _i, 2)) * sprite_get_width(ds_grid_get(dg_Scanlines, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
_x1 = XL1;
_x = _x1;
_font_sprite = Font1_SPRITE;
menu_focus_Bloom = ++_b;
ds_grid_set(dg_Main, Main_BLOOM, 9, _b);
dg_Bloom = ds_grid_create(0, _dg_HEIGHT);
dg_menu_idx = -1;
Bloom_ENABLE = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "STATE");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom_State"), 1));
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
if (ds_grid_get(dg_Bloom, dg_menu_idx, 5))
{
    ds_grid_set(dg_Bloom, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_Bloom, dg_menu_idx, 10, "OFF");
}
ds_grid_set(dg_Main, Main_BLOOM, 5, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Main, Main_BLOOM, 10, ds_grid_get(dg_Bloom, dg_menu_idx, 10));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_A = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "A");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.1655));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_B = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "B");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.006));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_C = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "C");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.02));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_D = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "D");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.013));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_E = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "E");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.44));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_F = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "F");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.51));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_G = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "G");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Bloom" + ds_grid_get(dg_Bloom, dg_menu_idx, 2)), 0.16));
ds_grid_set(dg_Bloom, dg_menu_idx, 6, 0);
ds_grid_set(dg_Bloom, dg_menu_idx, 7, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 8, ds_grid_get(dg_Bloom, dg_menu_idx, 5));
ds_grid_set(dg_Bloom, dg_menu_idx, 10, string_format(ds_grid_get(dg_Bloom, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_DEFAULT = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "RESTORE DEFAULTS");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_BACK = ++dg_menu_idx;
ds_grid_resize(dg_Bloom, dg_menu_idx + 1, ds_grid_height(dg_Bloom));
ds_grid_set(dg_Bloom, dg_menu_idx, 0, _x);
ds_grid_set(dg_Bloom, dg_menu_idx, 1, _y);
ds_grid_set(dg_Bloom, dg_menu_idx, 2, "BACK");
ds_grid_set(dg_Bloom, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Bloom, dg_menu_idx, 4, 1);
ds_grid_set(dg_Bloom, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Bloom, dg_menu_idx, 3)) + LEADING1);
Bloom_cursor = 0;
_i = ds_grid_width(dg_Bloom) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Bloom, _i, 11))
    {
        ds_grid_set(dg_Bloom, _i, 11, PI_MENU1);
    }
    _x = ds_grid_get(dg_Bloom, _i, 0);
    _x += (string_length(ds_grid_get(dg_Bloom, _i, 2)) * sprite_get_width(ds_grid_get(dg_Bloom, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
_x1 = XL1;
_x = _x1;
_font_sprite = Font1_SPRITE;
menu_focus_Blur = ++_b;
ds_grid_set(dg_Main, Main_BLUR, 9, _b);
dg_Blur = ds_grid_create(0, _dg_HEIGHT);
dg_menu_idx = -1;
Blur_ENABLE = ++dg_menu_idx;
ds_grid_resize(dg_Blur, dg_menu_idx + 1, ds_grid_height(dg_Blur));
ds_grid_set(dg_Blur, dg_menu_idx, 0, _x);
ds_grid_set(dg_Blur, dg_menu_idx, 1, _y);
ds_grid_set(dg_Blur, dg_menu_idx, 2, "STATE");
ds_grid_set(dg_Blur, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Blur, dg_menu_idx, 4, 1);
ds_grid_set(dg_Blur, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_Blur_State"), 1));
ds_grid_set(dg_Blur, dg_menu_idx, 8, ds_grid_get(dg_Blur, dg_menu_idx, 5));
if (ds_grid_get(dg_Blur, dg_menu_idx, 5))
{
    ds_grid_set(dg_Blur, dg_menu_idx, 10, "ON");
}
else
{
    ds_grid_set(dg_Blur, dg_menu_idx, 10, "OFF");
}
ds_grid_set(dg_Main, Main_BLUR, 5, ds_grid_get(dg_Blur, dg_menu_idx, 5));
ds_grid_set(dg_Main, Main_BLUR, 10, ds_grid_get(dg_Blur, dg_menu_idx, 10));
_y += (sprite_get_height(ds_grid_get(dg_Blur, dg_menu_idx, 3)) + LEADING1);
Blur_EDIT = ++dg_menu_idx;
ds_grid_resize(dg_Blur, dg_menu_idx + 1, ds_grid_height(dg_Blur));
ds_grid_set(dg_Blur, dg_menu_idx, 0, _x);
ds_grid_set(dg_Blur, dg_menu_idx, 1, _y);
ds_grid_set(dg_Blur, dg_menu_idx, 2, "EDIT");
ds_grid_set(dg_Blur, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Blur, dg_menu_idx, 4, 1);
ds_grid_set(dg_Blur, dg_menu_idx, 5, val(ds_map_find_value(_UserPref_dm, "_BlurA"), 0.85));
ds_grid_set(dg_Blur, dg_menu_idx, 6, 0);
ds_grid_set(dg_Blur, dg_menu_idx, 7, 1);
ds_grid_set(dg_Blur, dg_menu_idx, 8, ds_grid_get(dg_Blur, dg_menu_idx, 5));
ds_grid_set(dg_Blur, dg_menu_idx, 10, string_format(ds_grid_get(dg_Blur, dg_menu_idx, 5), 1, 4));
_y += (sprite_get_height(ds_grid_get(dg_Blur, dg_menu_idx, 3)) + LEADING1);
Blur_DEFAULT = ++dg_menu_idx;
ds_grid_resize(dg_Blur, dg_menu_idx + 1, ds_grid_height(dg_Blur));
ds_grid_set(dg_Blur, dg_menu_idx, 0, _x);
ds_grid_set(dg_Blur, dg_menu_idx, 1, _y);
ds_grid_set(dg_Blur, dg_menu_idx, 2, "RESTORE DEFAULTS");
ds_grid_set(dg_Blur, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Blur, dg_menu_idx, 4, 1);
ds_grid_set(dg_Blur, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Blur, dg_menu_idx, 3)) + LEADING1);
Blur_BACK = ++dg_menu_idx;
ds_grid_resize(dg_Blur, dg_menu_idx + 1, ds_grid_height(dg_Blur));
ds_grid_set(dg_Blur, dg_menu_idx, 0, _x);
ds_grid_set(dg_Blur, dg_menu_idx, 1, _y);
ds_grid_set(dg_Blur, dg_menu_idx, 2, "BACK");
ds_grid_set(dg_Blur, dg_menu_idx, 3, _font_sprite);
ds_grid_set(dg_Blur, dg_menu_idx, 4, 1);
ds_grid_set(dg_Blur, dg_menu_idx, 10, -1);
_y += (sprite_get_height(ds_grid_get(dg_Blur, dg_menu_idx, 3)) + LEADING1);
Blur_cursor = 0;
_i = ds_grid_width(dg_Blur) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Blur, _i, 11))
    {
        ds_grid_set(dg_Blur, _i, 11, PI_MENU1);
    }
    _x = ds_grid_get(dg_Blur, _i, 0);
    _x += (string_length(ds_grid_get(dg_Blur, _i, 2)) * sprite_get_width(ds_grid_get(dg_Blur, _i, 3)));
    _values_xl = max(_values_xl, _x);
    _i--;
}
menu_state = menu_focus_Main;
timer = 0;
Values_XR = _values_xl;
Values_XR += 32;
Values_XR += 8;
pressed_start = 0;
pressed_select = 0;
pressed_a = 0;
pressed_b = 0;
pressed_right = 0;
pressed_left = 0;
pressed_down = 0;
pressed_up = 0;
pressed_confirm1 = 0;
pressed_confirm2 = 0;
pressed_backout = 0;
pressed_move_cursor_v = 0;
pressed_move_cursor_h = 0;
DURATION0 = 4;
DURATION1 = 8;
SOUND_CONFIRM1 = get_audio_theme_track("_ChooseChar");
SOUND_CONFIRM2 = get_audio_theme_track("_ItemDrop");
SOUND_CURSOR1 = get_audio_theme_track("_CursorSpellMenu");
SOUND_CURSOR2 = get_audio_theme_track("_CursorFileSelect");
SOUND_CURSOR3 = get_audio_theme_track("_CursorRegisterName");
SOUND_BACK = get_audio_theme_track("_Stab");
SOUND_VOLUME = 0.65;
ds_grid_destroy(dg_menu);
dg_menu = undefined;
ds_map_destroy(_UserPref_dm);
_UserPref_dm = undefined;
