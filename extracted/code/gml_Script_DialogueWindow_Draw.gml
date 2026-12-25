var _SECTIONS = cnt_draw_rows >> 1;
if (!_SECTIONS)
{
    exit;
}
var _D3 = g.gui_state == g.gui_state_DIALOGUE3;
var _w, _h;
if (g.gui_window_can_draw)
{
    for (var _i = 1; _i <= 2; _i++)
    {
        var _rows;
        if (_i == 1)
        {
            if (!surface_exists(WINDOW_FRAME1_SRF) || surface_get_width(WINDOW_FRAME1_SRF) == 1)
            {
                if (!surface_exists(WINDOW_FRAME1_SRF))
                {
                    WINDOW_FRAME1_SRF = surface_create(1, 1);
                }
                surface_resize(WINDOW_FRAME1_SRF, CLMS << 3, ROWS_DEF << 3);
                surface_set_target(WINDOW_FRAME1_SRF);
                draw_clear_alpha(c_black, 0);
            }
            else
            {
                continue;
            }
            _rows = ROWS_DEF;
        }
        else if (_i == 2)
        {
            if (!surface_exists(WINDOW_FRAME2_SRF) || surface_get_width(WINDOW_FRAME2_SRF) == 1)
            {
                if (!surface_exists(WINDOW_FRAME2_SRF))
                {
                    WINDOW_FRAME2_SRF = surface_create(1, 1);
                }
                surface_resize(WINDOW_FRAME2_SRF, CLMS << 3, ROWS_SHOP << 3);
                surface_set_target(WINDOW_FRAME2_SRF);
                draw_clear_alpha(c_black, 0);
            }
            else
            {
                continue;
            }
            _rows = ROWS_SHOP;
        }
        for (var _j = 0; _j < _rows; _j++)
        {
            var _data;
            if (_j == 0 || _j == (_rows - 1) || (_i == 2 && _j == (ROWS_DEF - 1)))
            {
                _data = TSRC_DATA1;
            }
            else
            {
                _data = TSRC_DATA2;
            }
            var _k = string_length(_data) - 1;
            while (_k >= 0)
            {
                var _val = string_char_at(_data, _k + 1);
                if (_val == "0" || _val == "1" || _val == "2")
                {
                    var _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_val));
                    _tsrc = clamp(_tsrc, 0, 255);
                    var _ts_x = ((_tsrc >> 0) & 15) << 3;
                    var _ts_y = ((_tsrc >> 4) & 15) << 3;
                    var _x = _k << 3;
                    var _y = _j << 3;
                    draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
                }
                _k--;
            }
        }
        surface_reset_target();
    }
    _w = clms << 3;
    _h = cnt_draw_rows << 3;
    draw_sprite_(525, 0, drawX, drawY, -1, _w, _h, background_colour);
    pal_swap_set(global.palette_image, global.PI_GUI1);
    if (!_D3)
    {
        if (surface_exists(WINDOW_FRAME1_SRF))
        {
            draw_surface_part(WINDOW_FRAME1_SRF, 0, 0, _w, _h, drawX, drawY);
        }
    }
    else if (surface_exists(WINDOW_FRAME2_SRF))
    {
        draw_surface_part(WINDOW_FRAME2_SRF, 0, 0, _w, _h, drawX, drawY);
    }
    pal_swap_reset();
}
if (writ_char_pos && _SECTIONS > 1)
{
    var _Z2 = g.dialogue_source && g.dialogue_source.object_index == Zelda && g.dialogue_source.ver == 2;
    var _FONT = val(ds_map_find_value(dm_dialogue, g.dialogue_source.dialogue_datakey + dialogue_ver + "_Font"), ds_list_find_value(global.dl_game_font, global.game_font_idx));
    var _LINES = min(writ_line_idx + 1, _SECTIONS - 1);
    var _x1 = drawX + text_x_off;
    var _y1 = drawY + text_y_off;
    if (_Z2)
    {
        _x1 = (g.rm_w_ >> 3) << 3;
        _y1 = (viewYC() >> 3) << 3;
        _y1 -= 24;
        _y1 += 4;
    }
    for (var _i = 0; _i < _LINES; _i++)
    {
        var _x;
        if (_Z2)
        {
            _x = g.rm_w_ - ((ds_grid_get(dg_dlg, _i, 1) << 3) >> 1);
        }
        else
        {
            _x = _x1;
        }
        var _y = _y1 + (_i << 4);
        draw_text_(_x, _y, ds_list_find_value(dl_lines_written, _i), _FONT);
    }
}
if (cnt_draw_rows == rows && writ_char_pos >= string_length(dialogue) && !is_undefined(g.dialogue_source.dk_spawn))
{
    var _val = val(ds_map_find_value(g.dm_spawn, g.dialogue_source.dk_spawn + "_Arrow"), -1);
    if (_val + 1)
    {
        var _x = drawX + (_w >> 1);
        var _y = (drawY + _h) - 14;
        _val &= 3;
        var _x_scale = 1;
        var _y_scale = 1;
        switch (_val)
        {
            case 0:
                _x_scale = 1;
                _y_scale = 1;
                break;
            case 1:
                _x_scale = 1;
                _y_scale = 1;
                break;
            case 2:
                _x_scale = 1;
                _y_scale = -1;
                break;
            case 3:
                _x_scale = -1;
                _y_scale = 1;
                break;
        }
        _val *= 90;
        draw_sprite_(690, 0, _x, _y, global.PI_GUI1, _x_scale, _y_scale, 16777215, 1, _val);
    }
}
if (_D3 && cnt_draw_rows == rows && writ_char_pos >= string_length(dialogue))
{
    var _y = (drawY + (rows << 3)) - 16;
    var _x = drawX + 24;
    draw_text_(_x, _y, TEXT_ACCEPT);
    _x = drawX + 72;
    draw_text_(_x, _y, TEXT_DECLIN);
    if (cursor_option == Input.R)
    {
        _x = drawX + 64;
    }
    else
    {
        _x = drawX + 16;
    }
    _x += -1;
    draw_sprite(SPR_CURSOR, 0, _x, _y);
}
canDrawSections = 0;
cnt_draw_rows = 0;
