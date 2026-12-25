var _rm_name = "_WestA_00";
var _AREA_NAME = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Area"), g.area_name);
var _DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Num"), g.dungeon_num);
var _Entrance_COUNT = val(ds_map_find_value(g.dm_rm, _AREA_NAME + "_Entrance" + "_Count"));
var _Entrance_ExitName = val(ds_map_find_value(g.dm_rm, get_dk_dungeon_entrance(_DUNGEON_NUM)), "_WestA_0000");
var _Entrance_ExitID = str_hex(string_copy(_Entrance_ExitName, string_length("_WestA_") + 2 + 1, 2));
var _Entrance_RmName = string_copy(_Entrance_ExitName, 1, string_length("_WestA_") + 2);
var _Entrance_Page = val(ds_map_find_value(g.dm_rm, _Entrance_ExitName + "_Page"));
var _Entrance_Open = 0;
var _dg_Entrance;
if (_Entrance_COUNT)
{
    _dg_Entrance = ds_grid_create(_Entrance_COUNT, 5);
    for (_i = 0; _i < _Entrance_COUNT; _i++)
    {
        _Entrance_ExitName = val(ds_map_find_value(g.dm_rm, _AREA_NAME + "_Entrance" + hex_str(_i + 1)), "_WestA_0000");
        _Entrance_ExitID = str_hex(string_copy(_Entrance_ExitName, string_length("_WestA_") + 2 + 1, 2));
        _Entrance_RmName = string_copy(_Entrance_ExitName, 1, string_length("_WestA_") + 2);
        _Entrance_Page = val(ds_map_find_value(g.dm_rm, _Entrance_ExitName + "_Page"));
        _Entrance_Open = val(ds_map_find_value(g.dm_rm, _Entrance_ExitName + "_Open"));
        ds_grid_set(_dg_Entrance, _i, 0, _Entrance_ExitName);
        ds_grid_set(_dg_Entrance, _i, 1, _Entrance_ExitID);
        ds_grid_set(_dg_Entrance, _i, 2, _Entrance_RmName);
        ds_grid_set(_dg_Entrance, _i, 3, _Entrance_Page);
        ds_grid_set(_dg_Entrance, _i, 4, _Entrance_Open);
    }
}
var _x_base = 0;
var _y_base = 0;
_x_base += 8;
_y_base += 8;
var _DRAW_CLM_LFT = _x_base >> 3;
var _DNGN_CLM_LFT = _DRAW_CLM_LFT - 1;
_DNGN_CLM_LFT += paper_drawn_clms;
_DNGN_CLM_LFT -= MapPaper_CLMS;
_DNGN_CLM_LFT += 1;
_DNGN_CLM_LFT += map_clm_off;
var _DRAW_ROW_TOP = _y_base >> 3;
var _DNGN_ROW_TOP = _DRAW_ROW_TOP - 1;
_DNGN_ROW_TOP += paper_drawn_rows;
_DNGN_ROW_TOP -= MapPaper_ROWS;
_DNGN_ROW_TOP += 1;
_DNGN_ROW_TOP += map_row_off;
pal_swap_set(global.palette_image, global.PI_GUI1);
var _i = ds_grid_width(dg_dngn_map) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_dngn_map, _i, 7) && !g.dev_DungeonMapShowAll)
    {
    }
    else
    {
        var _clm = _DNGN_CLM_LFT + ds_grid_get(dg_dngn_map, _i, 0);
        var _row = _DNGN_ROW_TOP + ds_grid_get(dg_dngn_map, _i, 1);
        if (_clm < _DRAW_CLM_LFT || _clm >= (_DRAW_CLM_LFT + (paper_drawn_clms - 2)) || _row < _DRAW_ROW_TOP || _row >= (_DRAW_ROW_TOP + (paper_drawn_rows - 2)))
        {
        }
        else
        {
            var _x_scale = ds_grid_get(dg_dngn_map, _i, 3);
            var _y_scale = ds_grid_get(dg_dngn_map, _i, 4);
            var _x = _clm << 3;
            _x += (!_x_scale << 3);
            var _y = _row << 3;
            _y += (!_y_scale << 3);
            var _tsrc = ds_grid_get(dg_dngn_map, _i, 2);
            var _ts_xl = ((_tsrc >> 0) & 15) << 3;
            var _ts_yt = ((_tsrc >> 4) & 15) << 3;
            draw_background_part_ext(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _x, _y, _x_scale, _y_scale, c_white, 1);
            if (_Entrance_COUNT && g.counter0 & 32)
            {
                _x_base = (_clm << 3) + 4;
                _y_base = (_row << 3) + 4;
                _rm_name = ds_grid_get(dg_dngn_map, _i, 5);
                var _page = ds_grid_get(dg_dngn_map, _i, 6);
                for (var _j = 0; _j < _Entrance_COUNT; _j++)
                {
                    _Entrance_ExitName = ds_grid_get(_dg_Entrance, _j, 0);
                    _Entrance_ExitID = ds_grid_get(_dg_Entrance, _j, 1);
                    _Entrance_RmName = ds_grid_get(_dg_Entrance, _j, 2);
                    _Entrance_Page = ds_grid_get(_dg_Entrance, _j, 3);
                    _Entrance_Open = ds_grid_get(_dg_Entrance, _j, 4);
                    if (_Entrance_RmName != _rm_name || _Entrance_Page != _page || !_Entrance_Open)
                    {
                        continue;
                    }
                    _Entrance_ExitDir = (_Entrance_ExitID & 240) >> 4;
                    if (!_Entrance_ExitDir)
                    {
                        _EntranceArrow_SPR = ds_list_find_value(dl_DngnEntranceArrow_SPR, bitNum(4));
                    }
                    else
                    {
                        _EntranceArrow_SPR = ds_list_find_value(dl_DngnEntranceArrow_SPR, bitNum(_Entrance_ExitDir));
                    }
                    _x = _x_base;
                    _y = _y_base;
                    if (!_Entrance_ExitDir)
                    {
                        _y -= 3;
                    }
                    else
                    {
                        _x += (DngnEntranceArrow_XYOff * bit_dir(_Entrance_ExitDir & 3));
                        _y += (DngnEntranceArrow_XYOff * bit_dir(_Entrance_ExitDir & 12));
                    }
                    draw_sprite_(_EntranceArrow_SPR, 0, _x, _y);
                }
            }
        }
    }
    _i--;
}
pal_swap_reset();
if (_Entrance_COUNT)
{
    ds_grid_destroy(_dg_Entrance);
    _dg_Entrance = undefined;
}
