if ((global.pc.x >> 8) != (global.pc.x_prev >> 8) || (global.pc.y >> 8) != (global.pc.y_prev >> 8))
{
    exit;
}
var _PAGE_X = global.pc.x >> 8;
var _PAGE_Y = global.pc.y >> 8;
if (!(_PAGE_X + 1) || !(_PAGE_Y + 1))
{
    exit;
}
var _SCENE_NAME = g.rm_name;
_SCENE_NAME = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Scene" + "_Name"), _SCENE_NAME);
var _DUNGEON_NUM = g.dungeon_num;
_DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Num"), _DUNGEON_NUM);
var _MAP_ALL_PAGES = 0;
if (_DUNGEON_NUM && val(ds_map_find_value(g.dm_rm, "_Map_Explored_Exception01" + _SCENE_NAME)) && !val(ds_map_find_value(f.dm_explored, _SCENE_NAME + "_Explored")))
{
    _MAP_ALL_PAGES = 1;
}
var _PAGE = hex_str((_PAGE_Y * g.rm_pages_x) + _PAGE_X);
ds_map_set(f.dm_explored, _SCENE_NAME + "_Explored" + "_Page" + _PAGE, 1);
ds_map_set(f.dm_explored, _SCENE_NAME + "_Explored", 1);
if (_DUNGEON_NUM)
{
    with (g.PAUSE_MENU)
    {
        var _qualifies = 0;
        var _IDX1 = 7;
        var _COUNT2 = ds_grid_width(dg_dngn_map);
        var _COUNT1;
        if (_MAP_ALL_PAGES)
        {
            _COUNT1 = g.rm_pages_x * g.rm_pages_y;
        }
        else
        {
            _COUNT1 = 1;
        }
        for (var _i = 0; _i < _COUNT1; _i++)
        {
            var _page;
            if (_MAP_ALL_PAGES)
            {
                _page = hex_str(_i);
            }
            else
            {
                _page = _PAGE;
            }
            ds_map_set(f.dm_explored, _SCENE_NAME + "_Explored" + "_Page" + _page, 1);
            var _datakey = _SCENE_NAME + "_Page" + _page + "_Map";
            var _clm = ds_map_find_value(g.dm_rm, _datakey + "_Idx");
            if (!_MAP_ALL_PAGES)
            {
                if (!is_undefined(_clm))
                {
                    dngn_map_pc_rc = (ds_grid_get(dg_dngn_map, _clm, 1) << 8) | ds_grid_get(dg_dngn_map, _clm, 0);
                }
            }
            if (!is_undefined(_clm))
            {
                update_dngn_vis_rc(ds_grid_get(dg_dngn_map, _clm, 0), ds_grid_get(dg_dngn_map, _clm, 1));
            }
            if (!is_undefined(_clm) && !ds_grid_get(dg_dngn_map, _clm, _IDX1))
            {
                ds_grid_set(dg_dngn_map, _clm, _IDX1, 1);
                switch (_DUNGEON_NUM)
                {
                    case 1:
                        ds_grid_set(dg_dngn_map_1, _clm, _IDX1, 1);
                        break;
                    case 2:
                        ds_grid_set(dg_dngn_map_2, _clm, _IDX1, 1);
                        break;
                    case 3:
                        ds_grid_set(dg_dngn_map_3, _clm, _IDX1, 1);
                        break;
                    case 4:
                        ds_grid_set(dg_dngn_map_4, _clm, _IDX1, 1);
                        break;
                    case 5:
                        ds_grid_set(dg_dngn_map_5, _clm, _IDX1, 1);
                        break;
                    case 6:
                        ds_grid_set(dg_dngn_map_6, _clm, _IDX1, 1);
                        break;
                    case 7:
                        ds_grid_set(dg_dngn_map_7, _clm, _IDX1, 1);
                        break;
                    case 8:
                        ds_grid_set(dg_dngn_map_8, _clm, _IDX1, 1);
                        break;
                }
                var _len = string_length(_SCENE_NAME) + 2;
                for (var _j = 0; _j < _COUNT2; _j++)
                {
                    if (ds_grid_get(dg_dngn_map, _j, 2) == 96)
                    {
                        var _val = ds_grid_get(dg_dngn_map, _j, 8);
                        if (is_string(_val))
                        {
                            var _count = string_length(_val) div (string_length("_WestA_") + 2 + 2);
                            for (var _k = 0; _k < _count; _k++)
                            {
                                var _exit_name = string_copy(_val, ((string_length("_WestA_") + 2 + 2) * _k) + 1, string_length("_WestA_") + 2 + 2);
                                var _val1 = val(ds_map_find_value(g.dm_rm, _exit_name + "_Page"), -1);
                                var _rm_name = string_copy(_exit_name, 1, string_length("_WestA_") + 2);
                                if (_rm_name == _SCENE_NAME && _val1 == str_hex(_page))
                                {
                                    ds_grid_set(dg_dngn_map, _j, _IDX1, 1);
                                    switch (_DUNGEON_NUM)
                                    {
                                        case 1:
                                            ds_grid_set(dg_dngn_map_1, _j, _IDX1, 1);
                                            break;
                                        case 2:
                                            ds_grid_set(dg_dngn_map_2, _j, _IDX1, 1);
                                            break;
                                        case 3:
                                            ds_grid_set(dg_dngn_map_3, _j, _IDX1, 1);
                                            break;
                                        case 4:
                                            ds_grid_set(dg_dngn_map_4, _j, _IDX1, 1);
                                            break;
                                        case 5:
                                            ds_grid_set(dg_dngn_map_5, _j, _IDX1, 1);
                                            break;
                                        case 6:
                                            ds_grid_set(dg_dngn_map_6, _j, _IDX1, 1);
                                            break;
                                        case 7:
                                            ds_grid_set(dg_dngn_map_7, _j, _IDX1, 1);
                                            break;
                                    }
                                    break;
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
