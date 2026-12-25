switch (ver)
{
    case 4:
        var _COUNT0 = val(ds_map_find_value(Water_dm, "_Waterfall_Count"));
        if (_COUNT0)
        {
            var _can_draw = 0;
            for (var _i = 0; _i < _COUNT0; _i++)
            {
                var _datakey0 = "_Waterfall" + hex_str(_i + 1);
                if (val(ds_map_find_value(Water_dm, _datakey0 + "_Active")))
                {
                    _can_draw = 1;
                    break;
                }
            }
            if (_can_draw)
            {
                var _H1 = 12;
                var _XOFF0 = 3 * sign(g.counter1 & 4);
                var _YOFF0 = 3;
                var _YOFF1 = 8 - ((g.counter1 >> 0) & 7);
                var _YOFF2 = 2;
                var _DEPTH = val(ds_map_find_value(Water_dm, "_Depth"));
                if (!surface_exists(Water_surf1))
                {
                    var _surf_w = 16;
                    var _surf_h = 8;
                    Water_surf1 = surface_create(_surf_w, _surf_h);
                    surface_set_target(Water_surf1);
                    draw_clear_alpha(c_black, 0);
                    for (var _i = 0; _i < (_surf_w >> 3); _i++)
                    {
                        for (var _j = 0; _j < (_surf_h >> 3); _j++)
                        {
                            var _tsrc = Water_TSRC1 + 2;
                            draw_background_part(ts_Natural_1a_WRB, ((_tsrc >> 0) & 15) << 3, ((_tsrc >> 4) & 15) << 3, 8, 8, _i << 3, _j << 3);
                        }
                    }
                    surface_reset_target();
                }
                for (var _i = 0; _i < _COUNT0; _i++)
                {
                    var _datakey0 = "_Waterfall" + hex_str(_i + 1);
                    if (val(ds_map_find_value(Water_dm, _datakey0 + "_Active")))
                    {
                        if (is_undefined(ds_map_find_value(Water_dm, _datakey0 + "_Surface")) || !surface_exists(ds_map_find_value(Water_dm, _datakey0 + "_Surface")))
                        {
                            var _xl0 = val(ds_map_find_value(Water_dm, _datakey0 + "_XL"));
                            var _yt0 = val(ds_map_find_value(Water_dm, _datakey0 + "_YT"));
                            var _clms = val(ds_map_find_value(Water_dm, _datakey0 + "_Clms"));
                            var _rows = val(ds_map_find_value(Water_dm, _datakey0 + "_Rows"));
                            if (_clms > 0 && _rows > 0)
                            {
                                var _surf_w = _clms << 3;
                                var _surf_h = (_rows + 1) << 3;
                                ds_map_set(Water_dm, _datakey0 + "_Surface", surface_create(_surf_w, _surf_h));
                                surface_set_target(ds_map_find_value(Water_dm, _datakey0 + "_Surface"));
                                draw_clear_alpha(c_black, 0);
                                for (_i = 0; _i < (_surf_w >> 3); _i++)
                                {
                                    for (var _j = 0; _j < (_surf_h >> 3); _j++)
                                    {
                                        var _x_scale = choose(1, -1);
                                        var _y_scale = choose(1, -1);
                                        var _x = (_i << 3) + (!_x_scale << 3);
                                        var _y = (_j << 3) + (!_y_scale << 3);
                                        draw_background_part_ext(ts_Natural_1a_WRB, ((Water_TSRC2 >> 0) & 15) << 3, ((Water_TSRC2 >> 4) & 15) << 3, 8, 8, _x, _y, _x_scale, _y_scale, c_white, 1);
                                    }
                                }
                                surface_reset_target();
                            }
                        }
                    }
                }
                pal_swap_set(global.palette_image, palidx);
                for (var _i = 0; _i < _COUNT0; _i++)
                {
                    var _datakey0 = "_Waterfall" + hex_str(_i + 1);
                    if (val(ds_map_find_value(Water_dm, _datakey0 + "_Active")) && !is_undefined(ds_map_find_value(Water_dm, _datakey0 + "_Surface")) && surface_exists(ds_map_find_value(Water_dm, _datakey0 + "_Surface")))
                    {
                        var _xl0 = val(ds_map_find_value(Water_dm, _datakey0 + "_XL"));
                        var _yt0 = val(ds_map_find_value(Water_dm, _datakey0 + "_YT"));
                        var _xl1 = val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_XL"));
                        var _yt1 = val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_YT"));
                        var _w = val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Width"));
                        var _h = val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Height"));
                        var _surf_w = surface_get_width(ds_map_find_value(Water_dm, _datakey0 + "_Surface"));
                        var _surf_h = surface_get_height(ds_map_find_value(Water_dm, _datakey0 + "_Surface"));
                        _yt0 += _YOFF0;
                        _yt1 += _YOFF0;
                        var _xoff = _XOFF0 + ((_xl1 - _xl0) & 7);
                        var _count = (_w >> 3) + sign(_w & 7);
                        for (var _j = 0; _j < _count; _j++)
                        {
                            var _x = _xl1 + (_j << 3);
                            draw_surface_part(Water_surf1, _xoff, 0, min((_xl1 + _w) - _x, 8), 8 - (_YOFF2 - 1), _x, _yt1);
                        }
                        draw_surface_part(ds_map_find_value(Water_dm, _datakey0 + "_Surface"), (_surf_w - _w) >> 1, _YOFF1, _w, _h, _xl1, _yt1 + _YOFF2);
                    }
                }
                pal_swap_reset();
            }
        }
        break;
}
