with (g.PAUSE_MENU)
{
    var _val = argument[0];
    var _DUNGEON_NUM = _val;
    switch (_DUNGEON_NUM)
    {
        default:
            exit;
            break;
        case 1:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_1);
            break;
        case 2:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_2);
            break;
        case 3:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_3);
            break;
        case 4:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_4);
            break;
        case 5:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_5);
            break;
        case 6:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_6);
            break;
        case 7:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_7);
            break;
        case 8:
            ds_grid_copy(dg_dngn_map, dg_dngn_map_8);
            break;
    }
    map_clm_off = 0;
    map_row_off = 0;
    var _DIST = 1024;
    dungeon_vis_rgt = -_DIST;
    dungeon_vis_lft = _DIST;
    dungeon_vis_btm = -_DIST;
    dungeon_vis_top = _DIST;
    var _i = ds_grid_width(dg_dngn_map) - 1;
    while (_i >= 0)
    {
        var _datakey = ds_grid_get(dg_dngn_map, _i, 5);
        _datakey += "_Explored_Page";
        _datakey += hex_str(ds_grid_get(dg_dngn_map, _i, 6));
        if (g.dev_DungeonMapShowAll)
        {
            ds_grid_set(dg_dngn_map, _i, 7, 1);
        }
        else
        {
            ds_grid_set(dg_dngn_map, _i, 7, val(ds_map_find_value(f.dm_explored, _datakey)));
        }
        if (ds_grid_get(dg_dngn_map, _i, 7))
        {
            update_dngn_vis_rc(ds_grid_get(dg_dngn_map, _i, 0), ds_grid_get(dg_dngn_map, _i, 1));
        }
        _i--;
    }
    switch (_DUNGEON_NUM)
    {
        case 1:
            ds_grid_copy(dg_dngn_map_1, dg_dngn_map);
            break;
        case 2:
            ds_grid_copy(dg_dngn_map_2, dg_dngn_map);
            break;
        case 3:
            ds_grid_copy(dg_dngn_map_3, dg_dngn_map);
            break;
        case 4:
            ds_grid_copy(dg_dngn_map_4, dg_dngn_map);
            break;
        case 5:
            ds_grid_copy(dg_dngn_map_5, dg_dngn_map);
            break;
        case 6:
            ds_grid_copy(dg_dngn_map_6, dg_dngn_map);
            break;
        case 7:
            ds_grid_copy(dg_dngn_map_7, dg_dngn_map);
            break;
        case 8:
            ds_grid_copy(dg_dngn_map_8, dg_dngn_map);
            break;
    }
}
