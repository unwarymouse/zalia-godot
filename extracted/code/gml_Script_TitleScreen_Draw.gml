var _IDX1 = (g.counter1 >> 4) & 3;
if (!surface_exists(ds_list_find_value(dl_STAR_SKY, 0)))
{
    var _X1 = g.rm_w_ - 128;
    var _Y1 = g.rm_h - 240;
    _Y1 += 16;
    var _STAR_COUNT = ds_grid_width(dg_STAR_SKY);
    for (_i = 0; _i < 4; _i++)
    {
        if (!surface_exists(ds_list_find_value(dl_STAR_SKY, _i)))
        {
            ds_list_set(dl_STAR_SKY, _i, surface_create(g.rm_w, g.rm_h));
            surface_set_target(ds_list_find_value(dl_STAR_SKY, _i));
            draw_clear_alpha(c_black, 0);
            for (_j = 0; _j < _STAR_COUNT; _j++)
            {
                var _x = _X1 + ds_grid_get(dg_STAR_SKY, _j, 0) + 3;
                var _y = _Y1 + ds_grid_get(dg_STAR_SKY, _j, 1) + 3;
                var _idx = (ds_grid_get(dg_STAR_SKY, _j, 2) + _i) & 3;
                draw_point_colour(_x, _y, ds_grid_get(p.dg_color_seq, 1, _idx));
            }
            surface_reset_target();
        }
    }
    var _W = 256;
    var _H = 128;
    var _surf = surface_create(_W, _H);
    var _X0 = _X1 - (_W >> 1);
    var _X2 = _X1 - _W;
    var _Y0 = (_Y1 - _H) + 32;
    var _Y2 = (_Y1 + _H) - 8;
    var _i = ds_list_size(dl_STAR_SKY) - 1;
    while (_i >= 0)
    {
        surface_copy_part(_surf, 0, 0, ds_list_find_value(dl_STAR_SKY, _i), _X1, _Y1, _W, _H);
        surface_set_target(ds_list_find_value(dl_STAR_SKY, _i));
        draw_surface_ext(_surf, _X0, _Y0, 1, 1, 0, c_white, 1);
        draw_surface_ext(_surf, _X0 + _W, _Y0, 1, 1, 0, c_white, 1);
        draw_surface_part_ext(_surf, 0, 0, _W >> 1, _H, _X0, _Y1 + _H, 1, -1, 16777215, 1);
        draw_surface_ext(_surf, _X1 + _W, _Y1, 1, 1, 0, c_white, 1);
        draw_surface_ext(_surf, _X2, _Y2, -1, 1, 0, c_white, 1);
        draw_surface_ext(_surf, _X2 + _W, _Y2, -1, 1, 0, c_white, 1);
        surface_reset_target();
        _i--;
    }
    surface_free(_surf);
}
if (surface_exists(ds_list_find_value(dl_STAR_SKY, _IDX1)))
{
    draw_surface(ds_list_find_value(dl_STAR_SKY, _IDX1), 0, 0);
}
if (sstar_can_draw)
{
    var _x = SSTAR_BASEX + (SSTAR_MOVEX * sstar_moveNum);
    var _y = SSTAR_BASEY + (SSTAR_MOVEY * sstar_moveNum);
    draw_point_colour(_x, _y, ds_grid_get(p.dg_color_seq, 1, _IDX1));
}
if (rectInView(x, title_y, TITLE_SPR_W, TITLE_SPR_H))
{
    draw_sprite(TITLE_SPR, 0, x, title_y);
}
if (string_length(p.pal_rm_curr) && !surface_exists(Story_srf))
{
    var _XL0 = 24;
    var _XL1 = _XL0 + 56;
    var _XL2 = _XL1 + 8;
    var _yt = 0;
    var _DIST1 = 16;
    var _PI1 = global.PI_BGR4;
    var _PI2 = global.PI_BGR1;
    Story_srf = surface_create(Story_W, Story_H);
    surface_set_target(Story_srf);
    draw_clear_alpha(c_black, 0);
    draw_text_(_XL0, _yt, "AFTER GANON WAS DESTROYED,", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "IMPA TOLD LINK A SLEEPING", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "SPELL WAS CAST ON PRINCESS", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "ZELDA. SHE WILL WAKE ONLY", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "WITH THE POWER OF NO.3", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "TRIFORCE SEALED IN A PALACE", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "IN HYRULE. TO BREAK THE", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "SEAL, CRYSTALS MUST BE", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "PLACED IN STATUES IN 6", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "WELL GUARDED PALACES.", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "LINK SET OUT ON HIS MOST", -1, _PI1);
    _yt += _DIST1;
    draw_text_(_XL0, _yt, "ADVENTURESOME QUEST YET...", -1, _PI1);
    _yt += _DIST1;
    draw_sprite_(663, 0, _XL1, _yt, _PI2);
    draw_text_(_XL2, _yt, "1987 NINTENDO", -1, _PI2);
    surface_reset_target();
}
if (surface_exists(Story_srf) && rectInView(x, story_y, Story_W, Story_H))
{
    draw_surface(Story_srf, x, story_y);
}
if (dl_tile_layer_data != 0)
{
    var _dm_ts_info = -1;
    for (var _i = 0; _i < dg_terrain_W; _i++)
    {
        if (!surface_exists(ds_grid_get(dg_terrain, _i, 0)))
        {
            var _dm_layer_data = ds_list_find_value(dl_tile_layer_data, ds_grid_get(dg_terrain, _i, 2));
            var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
            var _tile_count = ds_list_size(_dl_tile);
            if (_tile_count)
            {
                if (_dm_ts_info == -1)
                {
                    var _ENCODED = get_scene_ts_data();
                    if (_ENCODED != -1)
                    {
                        _dm_ts_info = json_decode(_ENCODED);
                    }
                    if (_dm_ts_info == -1)
                    {
                        _dm_ts_info = ds_map_create();
                    }
                }
                ds_grid_set(dg_terrain, _i, 0, surface_create(room_width, room_height));
                surface_set_target(ds_grid_get(dg_terrain, _i, 0));
                draw_clear_alpha(c_black, 0);
                for (_j = 0; _j < _tile_count; _j++)
                {
                    var _tile_data = ds_list_find_value(_dl_tile, _j);
                    if (_tile_data)
                    {
                        var _scale_x;
                        if (_tile_data & 2147483648)
                        {
                            _scale_x = -1;
                        }
                        else
                        {
                            _scale_x = 1;
                        }
                        var _scale_y;
                        if (_tile_data & 1073741824)
                        {
                            _scale_y = -1;
                        }
                        else
                        {
                            _scale_y = 1;
                        }
                        _tile_data--;
                        _tile_data &= 1073741823;
                        _tile_data = abs(_tile_data);
                        var _tsrc = _tile_data & 255;
                        var _ts_x = ((_tsrc >> 0) & 15) << 3;
                        var _ts_y = ((_tsrc >> 4) & 15) << 3;
                        var _x = _j % tile_clms;
                        _x += (_scale_x == -1);
                        _x = _x << 3;
                        var _y = _j div tile_clms;
                        _y += (_scale_y == -1);
                        _y = _y << 3;
                        var _ts = 2;
                        if (_dm_ts_info != -1)
                        {
                            _ts = val(ds_map_find_value(_dm_ts_info, hex_str((_tile_data >> 8) & 255) + "_idx"), _ts);
                        }
                        draw_background_part_ext(_ts, _ts_x, _ts_y, 8, 8, _x, _y, _scale_x, _scale_y, c_white, 1);
                    }
                }
                surface_reset_target();
            }
        }
    }
    if (_dm_ts_info != -1)
    {
        ds_map_destroy(_dm_ts_info);
        _dm_ts_info = undefined;
    }
}
for (var _i = 0; _i < dg_terrain_W; _i++)
{
    if (surface_exists(ds_grid_get(dg_terrain, _i, 0)))
    {
        pal_swap_set(global.palette_image, ds_grid_get(dg_terrain, _i, 1));
        draw_surface(ds_grid_get(dg_terrain, _i, 0), 0, 0);
        pal_swap_reset();
    }
}
var _color = 0;
var _j = ds_grid_width(dg_SeaSparkle) - 1;
while (_j >= 1)
{
    var _x = ds_grid_get(dg_SeaSparkle, 0, 1) + ds_grid_get(dg_SeaSparkle, _j, 1);
    _x += 16;
    var _y = ds_grid_get(dg_SeaSparkle, 0, 2) + ds_grid_get(dg_SeaSparkle, _j, 2);
    _color = ds_grid_get(dg_SeaSparkle, _j, 0) + (g.counter1 >> 4);
    _color = ds_grid_get(p.dg_color_seq, 1, _color & 3);
    draw_point_colour(_x, _y, _color);
    _j--;
}
draw_sprite_(SWORD_SPR, 0, SWORD_SPR_X, SWORD_SPR_Y, global.PI_MOB_ORG);
