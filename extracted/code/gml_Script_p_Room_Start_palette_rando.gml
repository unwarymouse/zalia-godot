var _scene_used = g.rm_name;
if (global.SceneRando_enabled)
{
    _scene_used = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), _scene_used);
}
if (room != rmB_Title && room != rmB_FileSelect && g.RandoPalette_state)
{
    if (g.room_type == "A")
    {
        if (g.dungeon_num || g.RandoPalette_state == 2)
        {
            _pal = ds_map_find_value(f.dm_rando, "_Palette_Rando" + _scene_used);
            if (!is_undefined(_pal))
            {
                pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_BGR1), string_length(_pal), _pal);
                if (g.dungeon_num)
                {
                    var _solid_wall_pi_pos = get_pal_pos(global.PI_BGR1);
                    var _dl_TILE_DEPTH_NAMES_COUNT = ds_list_size(g.dl_TILE_DEPTH_NAMES);
                    for (var _i = 0; _i < _dl_TILE_DEPTH_NAMES_COUNT; _i++)
                    {
                        var _dk = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
                        var _depth = ds_map_find_value(g.dm_TILE_DEPTH, _dk);
                        var _layer_name = ds_map_find_value(g.dm_tile_file, _dk + "_Depth" + "_Layer" + "_Name");
                        if (!is_undefined(_depth) && !is_undefined(_layer_name) && string_pos("FGWALL01_01", _layer_name))
                        {
                            var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
                            if (_idx != -1)
                            {
                                var _pi = ds_grid_get(dg_depth_pi, _idx, 1);
                                _solid_wall_pi_pos = get_pal_pos(_pi);
                                break;
                            }
                        }
                    }
                    var _color_shd = string_copy(pal_rm_def, _solid_wall_pi_pos + (global.PAL_CHAR_PER_COLOR * 2), global.PAL_CHAR_PER_COLOR);
                    _color_shd = str_hex(_color_shd);
                    var _LUM = max(0, floor(colour_get_value(_color_shd) * 0.8));
                    var _color = make_colour_hsv(colour_get_hue(_color_shd), colour_get_saturation(_color_shd), _LUM);
                    if (_color == C_WHT0 || _color == C_RED0 || _color == C_BLU0 || _color == C_GRN0 || _color == C_YLW0 || _color == C_MGN0 || _color == C_BLK0 || _color == C_CYN0 || _color == global.C_ALPHA0)
                    {
                        _color = C_BLK1;
                    }
                    for (var _i = 0; _i < _dl_TILE_DEPTH_NAMES_COUNT; _i++)
                    {
                        var _dk = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
                        var _depth = ds_map_find_value(g.dm_TILE_DEPTH, _dk);
                        var _layer_name = ds_map_find_value(g.dm_tile_file, _dk + "_Depth" + "_Layer" + "_Name");
                        if (!is_undefined(_depth) && !is_undefined(_layer_name))
                        {
                            if (string_pos("BGWALL01_01", _layer_name) || string_pos("WINDOW01", _layer_name))
                            {
                                var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
                                if (_idx != -1)
                                {
                                    var _pi = ds_grid_get(dg_depth_pi, _idx, 1);
                                    var _pos = get_pal_pos(_pi) + (global.PAL_CHAR_PER_COLOR * 2);
                                    _pal = color_str(_color);
                                    pal_rm_def = strReplaceAt(pal_rm_def, _pos, string_length(_pal), _pal);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    var _pal = ds_map_find_value(f.dm_rando, "_Palette_PC01");
    if (!is_undefined(_pal))
    {
        pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_PC1), string_length(_pal), _pal);
    }
    _pal = ds_map_find_value(f.dm_rando, "_Palette_Cucco01");
    if (!is_undefined(_pal))
    {
        pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_CUCCO1), string_length(_pal), _pal);
    }
}
