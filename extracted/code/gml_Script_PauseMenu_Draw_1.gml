var _type = 0;
_type |= (!surface_exists(MenuFrame_srf_SPELL) << 0);
_type |= (!surface_exists(MenuFrame_srf_ITEM) << 1);
_type |= (!surface_exists(MenuFrame_srf_MAP) << 2);
if (_type)
{
}
else
{
    exit;
}
if (_type & 1)
{
    MenuFrame_srf_SPELL = surface_create(MenuFrame_srf_SPELL_W, MenuFrame_srf_SPELL_H);
    surface_set_target(MenuFrame_srf_SPELL);
    draw_clear_alpha(c_black, 0);
    var _xl0 = 0;
    var _count0 = ds_grid_width(dg_win_tdata_spl);
    for (var _i = 0; _i < _count0; _i++)
    {
        var _yt0 = _i << 4;
        for (var _j = 0; _j < dg_tdata_H; _j++)
        {
            var _data1 = ds_grid_get(dg_win_tdata_spl, _i, _j);
            if (_data1 != 0)
            {
                var _k = string_length(_data1) - 1;
                while (_k >= 0)
                {
                    _tsrc = string_char_at(_data1, _k + 1);
                    if (_tsrc == "0" || _tsrc == "1" || _tsrc == "2")
                    {
                        _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_tsrc));
                        _ts_xl = ((_tsrc >> 0) & 15) << 3;
                        _ts_yt = ((_tsrc >> 4) & 15) << 3;
                        var _xl = _xl0 + (_k << 3);
                        _yt = _yt0 + (_j << 3);
                        draw_background_part(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
                    }
                    _k--;
                }
            }
        }
    }
    _xl0 = 0;
    var _yt = 16;
    var _tsrc = TSRC_HORZ;
    var _ts_xl = ((_tsrc >> 0) & 15) << 3;
    var _ts_yt = ((_tsrc >> 4) & 15) << 3;
    for (var _i = 1; _i < (SpellWindow_CLMS - 1); _i++)
    {
        var _xl = _xl0 + (_i << 3);
        draw_background_part(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
    }
    surface_reset_target();
}
if (_type & 2)
{
    MenuFrame_srf_ITEM = surface_create(MenuFrame_srf_ITEM_W, MenuFrame_srf_ITEM_H);
    surface_set_target(MenuFrame_srf_ITEM);
    draw_clear_alpha(c_black, 0);
    var _xl0 = 0;
    var _count0 = ds_grid_width(dg_win_tdata_itm);
    for (var _i = 0; _i < _count0; _i++)
    {
        var _yt0 = _i << 4;
        for (var _j = 0; _j < dg_tdata_H; _j++)
        {
            var _data1 = ds_grid_get(dg_win_tdata_itm, _i, _j);
            if (_data1 != 0)
            {
                var _k = string_length(_data1) - 1;
                while (_k >= 0)
                {
                    var _tsrc = string_char_at(_data1, _k + 1);
                    if (_tsrc == "0" || _tsrc == "1" || _tsrc == "2")
                    {
                        _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_tsrc));
                        var _ts_xl = ((_tsrc >> 0) & 15) << 3;
                        var _ts_yt = ((_tsrc >> 4) & 15) << 3;
                        _xl = _xl0 + (_k << 3);
                        _yt = _yt0 + (_j << 3);
                        draw_background_part(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
                    }
                    _k--;
                }
            }
        }
    }
    var _xl = Items_Bar1_XOFF;
    var _yt = Items_Bar1_YOFF;
    draw_sprite_(525, 0, _xl, _yt + 0, -1, Items_Bar_W, 4, Items_Bar_COLOR1);
    draw_sprite_(525, 0, _xl, _yt + 1, -1, Items_Bar_W, 2, Items_Bar_COLOR2);
    _xl = Items_Bar2_XOFF;
    _yt = Items_Bar2_YOFF;
    draw_sprite_(525, 0, _xl, _yt + 0, -1, Items_Bar_W, 1, Items_Bar_COLOR1);
    draw_sprite_(525, 0, _xl, _yt + 1, -1, Items_Bar_W, 2, Items_Bar_COLOR2);
    _xl = Items_Bar3_XOFF;
    _yt = Items_Bar3_YOFF;
    draw_sprite_(525, 0, _xl, _yt + 0, -1, Items_Bar_W, 2, Items_Bar_COLOR2);
    draw_sprite_(525, 0, _xl, _yt + 2, -1, Items_Bar_W, 1, Items_Bar_COLOR1);
    surface_reset_target();
}
if (_type & 4)
{
    MenuFrame_srf_MAP = surface_create(MenuFrame_srf_MAP_W, MenuFrame_srf_MAP_H);
    surface_set_target(MenuFrame_srf_MAP);
    draw_clear_alpha(c_black, 0);
    var _xl0 = 0;
    var _count0 = ds_grid_width(dg_win_tdata_map);
    for (var _i = 0; _i < _count0; _i++)
    {
        var _yt0 = _i << 4;
        for (var _j = 0; _j < dg_tdata_H; _j++)
        {
            var _data1 = ds_grid_get(dg_win_tdata_map, _i, _j);
            if (_data1 != 0)
            {
                var _k = string_length(_data1) - 1;
                while (_k >= 0)
                {
                    var _tsrc = string_char_at(_data1, _k + 1);
                    if (_tsrc == "0" || _tsrc == "1" || _tsrc == "2")
                    {
                        _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_tsrc));
                        var _ts_xl = ((_tsrc >> 0) & 15) << 3;
                        var _ts_yt = ((_tsrc >> 4) & 15) << 3;
                        var _xl = _xl0 + (_k << 3);
                        var _yt = _yt0 + (_j << 3);
                        draw_background_part(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
                    }
                    _k--;
                }
            }
        }
    }
    surface_reset_target();
}
