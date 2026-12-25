if (PalView_enabled)
{
    PaletteEditor_draw_PalView();
    exit;
}
if (state != state_EDIT1A && state != state_EDIT1B && state != state_BGR_COLOR)
{
    exit;
}
if (ColorOutline1_Outline_W && !surface_exists(ColorOutline1_surf))
{
    var _w1 = ColorOutline1_Outline_W;
    ColorOutline1_surf = surface_create(ColorOutline1_W, ColorOutline1_H);
    surface_set_target(ColorOutline1_surf);
    draw_clear_alpha(c_black, 0);
    if (_w1 > 1)
    {
        draw_rect_(ColorOutline1_COLOR2, 0, 0, ColorOutline1_W, ColorOutline1_H, 1, 1);
    }
    if (_w1 > 0)
    {
        draw_rect_(ColorOutline1_COLOR1, _w1 >> 1, _w1 >> 1, ColorOutline1_W - _w1, ColorOutline1_H - _w1, 1, 1);
    }
    surface_reset_target();
}
if (state == state_EDIT1A || state == state_EDIT1B)
{
    if (PalEdit_Outline_W)
    {
        if (!surface_exists(PalEdit_Outline_surf))
        {
            var _w1 = PalEdit_Outline_W;
            var _w = PalEdit_PALS_W + (_w1 << 1);
            var _h = PalEdit_PALS_H + (_w1 << 1);
            var _yt = 0;
            PalEdit_Outline_surf = surface_create(_w, _h);
            surface_set_target(PalEdit_Outline_surf);
            draw_clear_alpha(c_black, 0);
            for (var _i = 0; _i < PalEdit_group_count; _i++)
            {
                var _xl = val(ds_map_find_value(PalEdit_dm, "_Group" + hex_str(_i + 1) + "_XL"));
                _w = val(ds_map_find_value(PalEdit_dm, "_Group" + hex_str(_i + 1) + "_Width"));
                _w += (_w1 << 1);
                if (_w1 > 1)
                {
                    draw_sprite_(525, 0, _xl, _yt, -1, _w, _h, 16777215);
                }
                if (_w1 > 0)
                {
                    draw_sprite_(525, 0, _xl + (_w1 >> 1), _yt + (_w1 >> 1), -1, _w - _w1, _h - _w1, 0);
                }
            }
            surface_reset_target();
        }
        draw_surface(PalEdit_Outline_surf, PalEdit_xl, PalEdit_yt);
    }
    var _ColorOutline1_xl = 0;
    var _ColorOutline1_yt = 0;
    for (var _i = 0; _i < PalEdit_PAL_COUNT; _i++)
    {
        var _dk1 = "_Palette" + hex_str(_i + 1);
        var _xl = PalEdit_xl;
        _xl += PalEdit_Outline_W;
        _xl += val(ds_map_find_value(PalEdit_dm, _dk1 + "_XL"));
        for (var _j = 0; _j < global.COLORS_PER_PALETTE; _j++)
        {
            var _dk2 = _dk1 + "_Color" + hex_str(_j + 1);
            var _yt = PalEdit_yt;
            _yt += PalEdit_Outline_W;
            _yt += (PalEdit_SCALE * _j);
            var _w = PalEdit_SCALE;
            var _h = _w;
            if (val(ds_map_find_value(PalEdit_dm, _dk2 + "_Editing")))
            {
                _ColorOutline1_xl = _xl - ColorOutline1_Outline_W;
                _ColorOutline1_yt = _yt - ColorOutline1_Outline_W;
            }
            var _color = p.C_GRN0;
            if (val(ds_map_find_value(PalEdit_dm, _dk2 + "_UseTinted")))
            {
                _color = val(ds_map_find_value(PalEdit_dm, _dk2 + "_Tinted"), _color);
            }
            else
            {
                _color = val(ds_map_find_value(PalEdit_dm, _dk2), _color);
            }
            draw_sprite_(525, 0, _xl, _yt, -1, _w, _h, _color);
        }
    }
    if (_ColorOutline1_xl)
    {
        draw_surface(ColorOutline1_surf, _ColorOutline1_xl, _ColorOutline1_yt);
    }
}
if (state == state_EDIT1B || state == state_BGR_COLOR)
{
    if (!surface_exists(ColorGrid_surf))
    {
        var _w1 = ColorGrid_Outline_W;
        ColorGrid_surf = surface_create(ColorGrid_W, ColorGrid_H);
        surface_set_target(ColorGrid_surf);
        draw_clear_alpha(c_black, 0);
        if (_w1 > 1)
        {
            draw_sprite_(525, 0, 0, 0, -1, ColorGrid_W, ColorGrid_H, 16777215);
        }
        if (_w1 > 0)
        {
            draw_sprite_(525, 0, _w1 >> 1, _w1 >> 1, -1, ColorGrid_W - _w1, ColorGrid_H - _w1, 0);
        }
        var _w = ColorGrid_SCALE;
        var _h = _w;
        for (var _i = 0; _i < ColorGrid_ROWS; _i++)
        {
            for (var _j = 0; _j < ColorGrid_CLMS; _j++)
            {
                var _xl = (_w * _j) + _w1;
                var _yt = (_h * _i) + _w1;
                var _idx = (ColorGrid_CLMS * _i) + _j;
                var _color = ds_list_find_value(ColorGrid_dl_colors, _idx);
                draw_sprite_(525, 0, _xl, _yt, -1, _w, _h, _color);
            }
        }
        surface_reset_target();
    }
    draw_surface(ColorGrid_surf, ColorGrid_xl, ColorGrid_yt);
}
if (Cursor_can_draw)
{
    Cursor_can_draw = 0;
    PaletteEditor_draw_cursor(Cursor_xl, Cursor_yt);
}
var _DIST1, _DIST2, _W2, _H2;
if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
{
    var _TEXT_OLD_COLOR = "OLD COLOR ";
    var _TEXT_NEW_COLOR = "NEW COLOR ";
    var _TEXT_SPACING = "  ";
    var _text = "";
    var _PAD1 = 3;
    var _H1 = Font1_H + (_PAD1 << 1);
    _W2 = PalEdit_SCALE;
    _H2 = PalEdit_SCALE;
    _DIST1 = Font1_H * 2;
    _DIST2 = _W2 + (PalEdit_Outline_W << 1);
    var _XL0 = PalEdit_xl;
    _XL0 += _PAD1;
    var _YT0 = max(PalEdit_yt + PalEdit_PALS_H, ColorGrid_yt + ColorGrid_H);
    _YT0 += 4;
    var _yt1 = _YT0;
    if (state == state_EDIT1A || state == state_EDIT1B)
    {
        _text = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Name"), "?");
        _w1 = (string_length(_text) * Font1_W) + (_PAD1 << 1);
        draw_sprite_(525, 0, _XL0 - _PAD1, _yt1 - _PAD1, -1, _w1, _H1, 0, gui_Background_ALPHA);
        draw_text_(_XL0, _yt1, _text, Font1_sprite);
    }
    _text = _TEXT_OLD_COLOR + _TEXT_SPACING + color_str(color_old);
    var _w1 = (string_length(_text) * Font1_W) + (_PAD1 << 1);
    var _xl = _XL0;
    _xl += (string_length(_TEXT_OLD_COLOR) * Font1_W);
    _yt1 += _DIST1;
    var _yt = _yt1 + (Font1_H >> 1);
    _yt -= (_H2 >> 1);
    draw_sprite_(525, 0, _XL0 - _PAD1, _yt1 - _PAD1, -1, _w1, _H1, 0, gui_Background_ALPHA);
    draw_surface(ColorOutline1_surf, _xl - PalEdit_Outline_W, _yt - PalEdit_Outline_W);
    draw_sprite_(525, 0, _xl, _yt, -1, _W2, _H2, color_old);
    draw_text_(_XL0, _yt1, _text, Font1_sprite);
    if (state == state_EDIT1B || state == state_BGR_COLOR)
    {
        _text = _TEXT_NEW_COLOR + _TEXT_SPACING + color_str(color_new);
        _w1 = (string_length(_text) * Font1_W) + (_PAD1 << 1);
        _xl = _XL0;
        _xl += (string_length(_TEXT_NEW_COLOR) * Font1_W);
        _yt1 += _DIST1;
        _yt = _yt1 + (Font1_H >> 1);
        _yt -= (_H2 >> 1);
        draw_sprite_(525, 0, _XL0 - _PAD1, _yt1 - _PAD1, -1, _w1, _H1, 0, gui_Background_ALPHA);
        draw_surface(ColorOutline1_surf, _xl - PalEdit_Outline_W, _yt - PalEdit_Outline_W);
        draw_sprite_(525, 0, _xl, _yt, -1, _W2, _H2, color_new);
        draw_text_(_XL0, _yt1, _text, Font1_sprite);
    }
}
if (Info1_can_draw)
{
    draw_sprite_(525, 0, Info1Area_xl, Info1Area_yt, -1, Info1Area_W, Info1Area_h, Info1Background_COLOR, Info1Background_ALPHA);
    var _i = ds_grid_width(Info1_dg) - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(Info1_dg, _i, 4))
        {
            var _text = ds_grid_get(Info1_dg, _i, 0);
            var _xl = ds_grid_get(Info1_dg, _i, 1);
            var _yt = ds_grid_get(Info1_dg, _i, 2);
            draw_text_(_xl, _yt, _text, Info1_FONT);
            for (var _j = 5; _j < Info1_dg_H; _j++)
            {
                var _sprite = ds_grid_get(Info1_dg, _i, _j++);
                if (!_sprite)
                {
                    break;
                }
                var _x = _xl + ds_grid_get(Info1_dg, _i, _j++);
                var _y = _yt + ds_grid_get(Info1_dg, _i, _j);
                draw_sprite_(_sprite, 0, _x, _y);
            }
        }
        _i--;
    }
}
if (state == state_EDIT1A && PalEdit_ViewColorInfo_enabled)
{
    var _AREA_XL0 = PalEdit_xl;
    var _AREA_YT0 = max(PalEdit_yt + PalEdit_PALS_H, ColorGrid_yt + ColorGrid_H) + 4 + (_DIST1 << 2);
    var _TEXT_XL0 = _AREA_XL0 + _DIST2 + Font1_W;
    var _PI = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
    for (var _i = 0; _i < global.COLORS_PER_PALETTE; _i++)
    {
        var _COLOR_BASE_CHAR = string_char_at(global.PAL_BASE_COLOR_ORDER, _i + 1);
        var _color = get_pal_color(pal_during_edit, _PI, _COLOR_BASE_CHAR);
        var _xl1 = _AREA_XL0;
        var _yt1 = _AREA_YT0 + (_DIST1 * _i);
        var _xl = _xl1;
        var _yt = _yt1;
        draw_surface(ColorOutline1_surf, _xl, _yt);
        _xl += PalEdit_Outline_W;
        _yt += PalEdit_Outline_W;
        draw_sprite_(525, 0, _xl, _yt, -1, _W2, _H2, _color);
        var _text = _COLOR_BASE_CHAR + ": " + color_str(_color) + ".";
        _text += (" H-" + hex_str(colour_get_hue(_color)));
        _text += (" S-" + hex_str(colour_get_saturation(_color)));
        _text += (" L-" + hex_str(colour_get_value(_color)));
        _text += (" B-" + hex_str(get_color_brightness(_color)));
        _xl = _TEXT_XL0;
        _yt = _yt1 + PalEdit_Outline_W + (_H2 >> 1);
        _yt -= (Font1_H >> 1);
        draw_text_(_xl, _yt, _text, Font1_sprite);
    }
}
