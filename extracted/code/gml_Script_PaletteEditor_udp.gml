var _XL0 = viewXL();
var _YT0 = viewYT();
gui_xl = _XL0 + gui_XLOFF;
gui_yt = _YT0 + gui_YTOFF;
if (global.palette_image_IS_SURFACE)
{
    if (!surface_exists(global.palette_image))
    {
        PalView_enabled = 0;
    }
}
else if (!sprite_exists(global.palette_image))
{
    PalView_enabled = 0;
}
if (PalView_enabled)
{
    PalView_w = global.palette_image_w * PalView_SCALE1;
    PalView_h = global.palette_image_h * PalView_SCALE1;
    PalView_xl = gui_xl;
    PalView_yt = gui_yt;
}
PalEdit_xl = _XL0 + PalEdit_X_BASE;
PalEdit_yt = gui_yt - PalEdit_Outline_W;
ColorGrid_xl = _XL0 + ColorGrid_X_BASE;
ColorGrid_yt = gui_yt;
ColorGrid_yt -= ColorGrid_Outline_W;
if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
{
    if (state == state_EDIT1A || state == state_EDIT1B)
    {
    }
    if (state == state_EDIT1B || state == state_BGR_COLOR)
    {
        Cursor_xl = ColorGrid_xl;
        Cursor_xl += ColorGrid_Outline_W;
        Cursor_xl += (ColorGrid_Cursor_clm * ColorGrid_SCALE);
        Cursor_xl += (ColorGrid_SCALE >> 1);
        Cursor_xl -= (Cursor_W >> 1);
        Cursor_yt = ColorGrid_yt;
        Cursor_yt += ColorGrid_Outline_W;
        Cursor_yt += (ColorGrid_Cursor_row * ColorGrid_SCALE);
        Cursor_yt += (ColorGrid_SCALE >> 1);
        Cursor_yt -= (Cursor_H >> 1);
    }
    else if (state == state_EDIT1A)
    {
        Cursor_xl = gui_xl;
        Cursor_xl += val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_XL"));
        Cursor_xl += (PalEdit_SCALE >> 1);
        Cursor_xl -= (Cursor_W >> 1);
        Cursor_yt = gui_yt;
        Cursor_yt += (PalEdit_Cursor_row * PalEdit_SCALE);
        Cursor_yt += (PalEdit_SCALE >> 1);
        Cursor_yt -= (Cursor_H >> 1);
    }
    if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
    {
        Cursor_can_draw = g.counter0 & 8;
    }
    if (state == state_EDIT1A || state == state_EDIT1B)
    {
        for (var _i = 0; _i < PalEdit_PAL_COUNT; _i++)
        {
            var _pi = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(_i + 1) + "_Palette" + "_Index"));
            for (var _j = 0; _j < global.COLORS_PER_PALETTE; _j++)
            {
                var _dk = "_Palette" + hex_str(_i + 1) + "_Color" + hex_str(_j + 1);
                var _color = get_pal_color(p.pal_rm_new, _pi, string_char_at(global.PAL_BASE_COLOR_ORDER, _j + 1));
                ds_map_set(PalEdit_dm, _dk, _color);
                _color = merge_colour(_color, c_black, 0.7);
                ds_map_set(PalEdit_dm, _dk + "_Tinted", _color);
                ds_map_set(PalEdit_dm, _dk + "_UseTinted", state == state_EDIT1B && (PalEdit_Cursor_clm != _i || PalEdit_Cursor_row != _j));
                ds_map_set(PalEdit_dm, _dk + "_Editing", state == state_EDIT1B && PalEdit_Cursor_clm == _i && PalEdit_Cursor_row == _j);
            }
        }
    }
}
Info1_can_draw = 0;
if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
{
    var _IS_PLAYSTATION = !is_undefined(Input.gamepad_name) && string_pos("playstation", string_lower(Input.gamepad_name));
    _IS_PLAYSTATION = 1;
    Info1Area_xl = _XL0 + Info1Area_X_BASE;
    Info1Area_yt = _YT0 + Info1Area_Y_BASE;
    var _xl = Info1Area_xl + Info1_PAD2;
    var _yt = Info1Area_yt + Info1_PAD2;
    for (var _i = 0; _i < Info1_dg_W; _i++)
    {
        ds_grid_set(Info1_dg, _i, 4, string_pos(string(state), string(ds_grid_get(Info1_dg, _i, 3))));
        if (ds_grid_get(Info1_dg, _i, 4))
        {
            Info1_can_draw = 1;
            ds_grid_set(Info1_dg, _i, 1, _xl);
            ds_grid_set(Info1_dg, _i, 1, ds_grid_get(Info1_dg, _i, 1) + 2);
            ds_grid_set(Info1_dg, _i, 2, _yt);
            ds_grid_set(Info1_dg, _i, 2, ds_grid_get(Info1_dg, _i, 2) + 1);
            _yt += Info1_DIST1;
            if (_IS_PLAYSTATION)
            {
                ds_grid_set(Info1_dg, _i, 5, val(ds_map_find_value(Input.Buttons_dm, sprite_get_name(ds_grid_get(Info1_dg, _i, 5)) + "_PlayStation" + "_Sprite"), ds_grid_get(Info1_dg, _i, 5)));
            }
            else
            {
                ds_grid_set(Info1_dg, _i, 5, val(ds_map_find_value(Input.Buttons_dm, sprite_get_name(ds_grid_get(Info1_dg, _i, 5)) + "_XBox" + "_Sprite"), ds_grid_get(Info1_dg, _i, 5)));
            }
        }
    }
    if (Info1_can_draw)
    {
        Info1Area_h = _yt - Info1Area_yt;
    }
}
