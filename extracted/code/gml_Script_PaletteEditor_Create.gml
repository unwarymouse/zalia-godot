show_debug_message("PaletteEditor_Create()");
var _dl = ds_list_create();
var _SCALE1 = 6;
dk_XL = "_XL";
depth = -264;
var _i = 0;
state_IDLE = _i++;
state_EDIT1A = _i++;
state_EDIT1B = _i++;
state_BGR_COLOR = _i++;
state = state_IDLE;
gui_PAD1 = 4;
gui_PAD2 = 8;
gui_PAD3 = 2;
gui_Background_ALPHA = 0.7;
gui_alignment = -1;
gui_state_at_sess_start = 0;
gui_XLOFF = gui_PAD3;
gui_YTOFF = gui_PAD3;
gui_xl = 0;
gui_yt = 0;
Font1_sprite = 654;
Font1_W = sprite_get_width(Font1_sprite);
Font1_H = sprite_get_height(Font1_sprite);
color_old = 0;
color_new = 0;
ColorOutline1_surf = 0;
ColorOutline1_COLOR1 = 0;
ColorOutline1_COLOR2 = 16777215;
ColorOutline1_Outline_W = 2;
ColorOutline1_W = _SCALE1 + (ColorOutline1_Outline_W << 1);
ColorOutline1_H = ColorOutline1_W;
PalView_enabled = 0;
PalView_SCALE1 = 2;
PalView_SCALE2 = PalView_SCALE1 << 1;
PalView_Outline_W = 2;
PalView_PAD1 = 2 * PalView_SCALE1;
PalView_w = (global.palette_image_w * PalView_SCALE1) + PalView_Outline_W;
PalView_h = (global.palette_image_h * PalView_SCALE1) + PalView_Outline_W;
PalView_XL = 8;
PalView_xl = PalView_XL;
PalView_YT = 40;
PalView_yt = PalView_YT;
PalView_PAL_COUNT_PC = val(ds_map_find_value(global.dm_pi, "PC_Count"));
PalView_PAL_COUNT_PC += 1;
PalView_PAL_COUNT_PC += val(ds_map_find_value(global.dm_pi, "SPELL_PC_Count"));
PalView_PAL_COUNT_CUCCO = val(ds_map_find_value(global.dm_pi, "CUCCO_Count"));
PalView_PAL_COUNT_CUCCO += 1;
PalView_PAL_COUNT_CUCCO += val(ds_map_find_value(global.dm_pi, "CUCCO_SPELL_Count"));
PalView_Outline_COLOR1 = 0;
PalView_Outline_COLOR2 = 16777215;
ObjPal_COL_SIZE = 4;
ObjPalOutline_W = 1;
ObjPal_DIST1 = ObjPal_COL_SIZE + ObjPalOutline_W;
ObjPalBgr1_W = ObjPal_COL_SIZE + (ObjPalOutline_W << 1);
ObjPalBgr1_H = ObjPal_COL_SIZE * global.COLORS_PER_PALETTE;
ObjPalBgr1_H += (ObjPalOutline_W * (global.COLORS_PER_PALETTE + 1));
ObjPalBgr2_W = ObjPalBgr1_W + (ObjPalOutline_W << 1);
ObjPalBgr2_H = ObjPalBgr1_H + (ObjPalOutline_W << 1);
ObjPal_YT_OFFSET = ObjPalBgr2_H;
ObjPal_YT_OFFSET += 2;
ObjPal_surf_W = ObjPalBgr2_W;
ObjPal_surf_H = ObjPalBgr2_H;
ObjPal_surf = surface_create(ObjPal_surf_W, ObjPal_surf_H);
ObjPal_FONT = 652;
ObjPal_FONT_W = sprite_get_width(ObjPal_FONT);
ObjPal_FONT_H = sprite_get_height(ObjPal_FONT);
Cursor_can_draw = 0;
Cursor_COLOR = 4235519;
Cursor_W = _SCALE1 + 4;
Cursor_H = Cursor_W;
Cursor_xl = 0;
Cursor_yt = 0;
Cursor_surf = 0;
PalEdit_SCALE = _SCALE1;
PalEdit_Outline_W = 2;
PalEdit_X_BASE = gui_XLOFF;
PalEdit_X_BASE -= PalEdit_Outline_W;
PalEdit_X_BASE = max(0, PalEdit_X_BASE);
PalEdit_xl = 0;
PalEdit_yt = 0;
PalEdit_Outline_surf = 0;
PalEdit_color_before_edit = 0;
PalEdit_dm = ds_map_create();
var _GROUP_SPACING = PalEdit_SCALE;
_GROUP_SPACING += 0;
var _count1 = 0;
PalEdit_group_count = 0;
var _xl = 0;
var _yt = 0;
ds_map_set(PalEdit_dm, "_Palette" + dk_XL, _xl);
ds_map_set(PalEdit_dm, "_Group" + hex_str(++PalEdit_group_count) + dk_XL, _xl);
if (val(ds_map_find_value(global.dm_pi, "BGR_Count")) > 0)
{
    _dk1 = "_Palette" + hex_str(++_count1);
    ds_map_set(PalEdit_dm, _dk1 + "_Name", "BGR 1");
    ds_map_set(PalEdit_dm, _dk1 + "_Palette" + "_Index", global.PI_BGR1);
    ds_map_set(PalEdit_dm, _dk1 + dk_XL, _xl);
    _xl += PalEdit_SCALE;
}
if (val(ds_map_find_value(global.dm_pi, "BGR_Count")) > 1)
{
    _dk1 = "_Palette" + hex_str(++_count1);
    ds_map_set(PalEdit_dm, _dk1 + "_Name", "BGR 2");
    ds_map_set(PalEdit_dm, _dk1 + "_Palette" + "_Index", global.PI_BGR2);
    ds_map_set(PalEdit_dm, _dk1 + dk_XL, _xl);
    _xl += PalEdit_SCALE;
}
if (val(ds_map_find_value(global.dm_pi, "BGR_Count")) > 2)
{
    _dk1 = "_Palette" + hex_str(++_count1);
    ds_map_set(PalEdit_dm, _dk1 + "_Name", "BGR 3");
    ds_map_set(PalEdit_dm, _dk1 + "_Palette" + "_Index", global.PI_BGR3);
    ds_map_set(PalEdit_dm, _dk1 + dk_XL, _xl);
    _xl += PalEdit_SCALE;
}
if (val(ds_map_find_value(global.dm_pi, "BGR_Count")) > 3)
{
    _dk1 = "_Palette" + hex_str(++_count1);
    ds_map_set(PalEdit_dm, _dk1 + "_Name", "BGR 4");
    ds_map_set(PalEdit_dm, _dk1 + "_Palette" + "_Index", global.PI_BGR4);
    ds_map_set(PalEdit_dm, _dk1 + dk_XL, _xl);
    _xl += PalEdit_SCALE;
}
if (val(ds_map_find_value(global.dm_pi, "BGR_Count")) > 4)
{
    _dk1 = "_Palette" + hex_str(++_count1);
    ds_map_set(PalEdit_dm, _dk1 + "_Name", "BGR 5");
    ds_map_set(PalEdit_dm, _dk1 + "_Palette" + "_Index", global.PI_BGR5);
    ds_map_set(PalEdit_dm, _dk1 + dk_XL, _xl);
    _xl += PalEdit_SCALE;
}
ds_map_set(PalEdit_dm, "_Group" + hex_str(PalEdit_group_count) + "_Width", _xl - val(ds_map_find_value(PalEdit_dm, "_Group" + hex_str(PalEdit_group_count) + dk_XL)));
PalEdit_PALS_W = _xl - val(ds_map_find_value(PalEdit_dm, "_Palette" + dk_XL));
PalEdit_PALS_H = global.COLORS_PER_PALETTE * PalEdit_SCALE;
PalEdit_PAL_COUNT = _count1;
PalEdit_Cursor_clm = 0;
PalEdit_Cursor_row = 0;
PalEdit_ViewColorInfo_KEY = "C";
PalEdit_ViewColorInfo_enabled = 0;
ColorGrid_VER = 2;
ColorGrid_surf = 0;
ColorGrid_SCALE = _SCALE1;
ColorGrid_Outline_W = 2;
ColorGrid_dl_colors = ds_list_create();
switch (ColorGrid_VER)
{
    default:
        ColorGrid_CLMS = sprite_get_width(spr_color_grid_2c);
        ColorGrid_ROWS = sprite_get_height(spr_color_grid_2c);
        for (_i = 0; _i < ColorGrid_ROWS; _i++)
        {
            for (_j = 0; _j < ColorGrid_CLMS; _j++)
            {
                var _idx = (_i << 4) | _j;
                var _color = ds_list_find_value(p.dl_COLOR, _idx);
                ds_list_add(ColorGrid_dl_colors, _color);
            }
        }
        break;
    case 2:
        ColorGrid_CLMS = p.ColorGrid_CLMS;
        ColorGrid_ROWS = p.ColorGrid_ROWS;
        ds_list_copy(ColorGrid_dl_colors, global.dl_COLOR01);
        if (ColorGrid_ROWS > ColorGrid_CLMS)
        {
            ds_list_clear(_dl);
            for (_j = 0; _j < ColorGrid_CLMS; _j++)
            {
                _i = ColorGrid_ROWS - 1;
                while (_i >= 0)
                {
                    var _idx = (ColorGrid_CLMS * _i) + _j;
                    ds_list_add(_dl, ds_list_find_value(ColorGrid_dl_colors, _idx));
                    _i--;
                }
            }
            ds_list_copy(ColorGrid_dl_colors, _dl);
            _val1 = ColorGrid_CLMS;
            _val2 = ColorGrid_ROWS;
            ColorGrid_CLMS = _val2;
            ColorGrid_ROWS = _val1;
        }
        break;
}
ColorGrid_Cursor_clm = 0;
ColorGrid_Cursor_row = 0;
ColorGrid_W = (ColorGrid_CLMS * ColorGrid_SCALE) + (ColorGrid_Outline_W << 1);
ColorGrid_H = (ColorGrid_ROWS * ColorGrid_SCALE) + (ColorGrid_Outline_W << 1);
ColorGrid_xl = 0;
ColorGrid_yt = 0;
ColorGrid_X_BASE = gui_XLOFF;
ColorGrid_X_BASE += PalEdit_PALS_W;
ColorGrid_X_BASE += gui_PAD2;
ColorGrid_X_BASE -= ColorGrid_Outline_W;
Info1_can_draw = 0;
Info1_FONT = 654;
Info1_FONT_W = sprite_get_width(Info1_FONT);
Info1_FONT_H = sprite_get_height(Info1_FONT);
Info1_PAD1 = 2;
Info1_PAD2 = 2;
Info1_DIST1 = Info1_FONT_H + Info1_PAD2;
Info1_DIST1 += 2;
Info1Background_COLOR = p.C_BLK1;
Info1Background_ALPHA = gui_Background_ALPHA;
Info1Area_h = 0;
Info1Area_xl = 0;
Info1Area_yt = 0;
var _dk1 = "GP-";
Info1_dg_H = 14;
Info1_dg = ds_grid_create(0, Info1_dg_H);
_i = -1;
var _j = 0;
var _dk2 = "B";
var _dk3 = _dk1 + _dk2;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, _dk3 + ": CANCEL CHANGES AND EXIT");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A) + string(state_EDIT1B) + string(state_BGR_COLOR));
_j = 0;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, "START: CONFIRM CHANGES AND EXIT");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A) + string(state_EDIT1B) + string(state_BGR_COLOR));
_j = 0;
_dk2 = "A";
_dk3 = _dk1 + _dk2;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, _dk3 + ": PICK NEW COLOR");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A) + string(state_EDIT1B));
_j = 0;
_dk2 = "X";
_dk3 = _dk1 + _dk2;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, _dk3 + "," + _dk3 + "+LT," + _dk3 + "+RT: RANDOMIZE COLOR(S)");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A));
_j = 0;
_dk2 = "Y";
_dk3 = _dk1 + _dk2;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, _dk3 + "," + _dk3 + "+LT," + _dk3 + "+RT: VIEW PREVIOUS COLOR(S)");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A) + string(state_EDIT1B) + string(state_BGR_COLOR));
_j = 0;
ds_grid_resize(Info1_dg, ++_i + 1, Info1_dg_H);
ds_grid_set(Info1_dg, _i, _j++, "PRESS '" + PalEdit_ViewColorInfo_KEY + "': TOGGLE COLOR INFO");
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, 0);
ds_grid_set(Info1_dg, _i, _j++, string(state_EDIT1A) + string(state_EDIT1B) + string(state_BGR_COLOR));
Info1_dg_W = ds_grid_width(Info1_dg);
var _len1 = string_length(_dk1);
_i = Info1_dg_W - 1;
while (_i >= 0)
{
    var _idx = 5;
    var _text = ds_grid_get(Info1_dg, _i, 0);
    _count1 = string_count(_dk1, _text);
    for (_j = 0; _j < _count1; _j++)
    {
        var _pos = string_pos(_dk1, _text);
        if (!_pos)
        {
            break;
        }
        _dk2 = string_char_at(_text, _pos + _len1);
        if (_pos > 1)
        {
            _val1 = string_copy(_text, 1, _pos - 1);
        }
        else
        {
            _val1 = "";
        }
        _text = _val1 + _dk2 + strR(_text, _pos + _len1 + 1);
        var _sprite = ds_map_find_value(Input.Buttons_dm, "_XBox_" + _dk2 + "_Sprite");
        if (!is_undefined(_sprite))
        {
            var _w = sprite_get_width(_sprite);
            var _h = sprite_get_height(_sprite);
            ds_grid_set(Info1_dg, _i, _idx, _sprite);
            _idx++;
            ds_grid_set(Info1_dg, _i, _idx, Info1_FONT_W * (_pos - 1));
            ds_grid_set(Info1_dg, _i, _idx, ds_grid_get(Info1_dg, _i, _idx) + (_w >> 1));
            if (_j)
            {
                ds_grid_set(Info1_dg, _i, _idx, ds_grid_get(Info1_dg, _i, _idx) - 3);
            }
            else
            {
                ds_grid_set(Info1_dg, _i, _idx, ds_grid_get(Info1_dg, _i, _idx) - 2);
            }
            _idx++;
            ds_grid_set(Info1_dg, _i, _idx, Info1_FONT_H >> 1);
            ds_grid_set(Info1_dg, _i, _idx, ds_grid_get(Info1_dg, _i, _idx) - 1);
            _idx++;
        }
        else
        {
            _idx += 3;
        }
    }
    ds_grid_set(Info1_dg, _i, 0, _text);
    _i--;
}
_len1 = 0;
_i = Info1_dg_W - 1;
while (_i >= 0)
{
    _len1 = max(_len1, string_length(ds_grid_get(Info1_dg, _i, 0)));
    _i--;
}
var _val1 = Info1_FONT_W * _len1;
_val1 += (Info1_PAD2 << 1);
Info1Area_W = _val1;
_val1 = ColorGrid_X_BASE + ColorGrid_W;
_val1 += 6;
var _val2 = viewW();
_val2 -= gui_PAD3;
_val2 -= Info1Area_W;
Info1Area_X_BASE = max(_val1, _val2);
Info1Area_Y_BASE = gui_PAD3;
DELAY1_DUR = 16;
DELAY2_DUR = 32;
DELAY3_DUR = 64;
DELAY4_DUR = 64;
DELAY5_DUR = 255;
timer = DELAY4_DUR;
PP = 0;
PP0 = 0;
PH = 0;
PH0 = 0;
CTL = 0;
SHF = 0;
ALT = 0;
CTL0 = 0;
SHF0 = 0;
ALT0 = 0;
EditRequested_Pal_counter = 0;
EditRequested_Bgr_counter = 0;
dl_hist_sess = ds_list_create();
dl_hist_room = ds_list_create();
pal_before_edit_sess = "";
pal_before_edit_color = "";
pal_during_edit = "";
BgrColor_before_edit = global.BackgroundColor_scene;
BgrColor_during_edit = BgrColor_before_edit;
ds_list_destroy(_dl);
_dl = undefined;
