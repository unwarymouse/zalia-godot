var _exit_curr = argument[0];
var _exit_from = argument[1];
var _rm_name = "_WestA_00";
var _RM_NAME = get_exit_rm_name(_exit_curr);
var _AREA_NAME = string_copy(_RM_NAME, 1, string_length("_WestA_"));
var _DUNGEON_NUM = get_dungeon_num(_RM_NAME);
var _VIEW_DATA = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_View" + "_Data"));
var _rc = 0;
var _TSRC_BASE = 48;
var _TSRC_ELEV = 96;
var _PAGES_X = max(1, rm_get_wh(_RM_NAME, 0) >> 8);
var _PAGES_Y = max(1, rm_get_wh(_RM_NAME, 1) >> 8);
var _PAGES = _PAGES_X * _PAGES_Y;
var _dg_exit_dirs = ds_grid_create(_PAGES_X, _PAGES_Y);
var _clm1, _row1;
if (_exit_from == -1)
{
    var _exit_num = val(ds_map_find_value(g.dm_rm, _exit_curr + "_Num"));
    _clm1 = 0;
    _row1 = 0;
    if (_exit_num & 16)
    {
        _clm1 = _PAGES_X - 1;
    }
    _exit_from = _exit_curr;
}
else
{
    _dk1 = "_Dungeon" + hex_str(_DUNGEON_NUM);
    _dk1 += get_exit_rm_name(_exit_from);
    _dk1 += "_Page";
    var _exit_num = val(ds_map_find_value(g.dm_rm, _exit_curr + "_Num"));
    var _dk = val(ds_map_find_value(g.dm_rm, _exit_from + "_Page"));
    _dk = _dk1 + hex_str(_dk);
    _clm1 = val(ds_map_find_value(g.dm_rm, _dk + "_Map" + "_Clm"));
    _clm1 -= val(ds_map_find_value(g.dm_rm, _exit_curr + "_Page" + "_x"));
    if (_exit_num & 48)
    {
        _clm1 += sign_(_exit_num & 32);
    }
    _row1 = val(ds_map_find_value(g.dm_rm, _dk + "_Map" + "_Row"));
    _row1 -= val(ds_map_find_value(g.dm_rm, _exit_curr + "_Page" + "_y"));
    if (_exit_num & 192)
    {
        _dk = "_Destination_Row_Count";
        var _count = max(abs(val(ds_map_find_value(g.dm_rm, _exit_from + _dk))), abs(val(ds_map_find_value(g.dm_rm, _exit_curr + _dk))));
        _row1 += (_count * sign_(_exit_num & 128));
    }
}
var _dk1 = "_Dungeon" + hex_str(_DUNGEON_NUM);
_dk1 += _RM_NAME;
_dk1 += "_Page";
var _dk2 = "_Dungeon" + hex_str(_DUNGEON_NUM) + "_Map";
for (var _i = 0; _i < _PAGES; _i++)
{
    var _page = _i;
    var _dk = _dk1 + hex_str(_page) + "_Map";
    var _page_x = _page % _PAGES_X;
    var _dk3 = _dk + "_Clm";
    var _clm = _clm1 + _page_x;
    ds_map_set(g.dm_rm, _dk3, _clm);
    if (map_clm_lft > _clm)
    {
        map_clm_lft = _clm;
    }
    if (map_clm_rgt < _clm)
    {
        map_clm_rgt = _clm;
    }
    ds_map_set(g.dm_rm, _dk2 + "_Clm" + "_Count", (map_clm_rgt - map_clm_lft) + 1);
    var _page_y = _page div _PAGES_X;
    _dk3 = _dk + "_Row";
    var _row = _row1 + _page_y;
    ds_map_set(g.dm_rm, _dk3, _row);
    if (map_row_btm < _row)
    {
        map_row_btm = _row;
    }
    if (map_row_top > _row)
    {
        map_row_top = _row;
    }
    ds_map_set(g.dm_rm, _dk2 + "_Row" + "_Count", (map_row_btm - map_row_top) + 1);
    for (var _j = 0; _j < 4; _j++)
    {
        for (var _k = 0; _k < 16; _k++)
        {
            var _exit_num = 1 << _j << 4;
            _exit_num |= _k;
            var _exit_name1 = _RM_NAME + hex_str(_exit_num);
            if (is_undefined(ds_map_find_value(g.dm_rm, _exit_name1 + "_Type")) || _page != ds_map_find_value(g.dm_rm, _exit_name1 + "_Page"))
            {
                continue;
            }
            ds_grid_set(_dg_exit_dirs, _page_x, _page_y, ds_grid_get(_dg_exit_dirs, _page_x, _page_y) | (_exit_num >> 4));
            break;
        }
    }
}
var _dl_elev_shaft_exits = ds_list_create();
for (var _i = 0; _i < 2; _i++)
{
    for (var _j = 0; _j < 16; _j++)
    {
        var _exit_name1 = _RM_NAME + hex_str((64 << _i) + _j);
        var _type = ds_map_find_value(g.dm_rm, _exit_name1 + "_Type");
        if (is_undefined(_type))
        {
            break;
        }
        if (is_exit_type(_type, g.EXIT_TYPE_ELEVATOR))
        {
            ds_list_add(_dl_elev_shaft_exits, _exit_name1);
        }
    }
}
for (var _i = 0; _i < _PAGES_Y; _i++)
{
    for (var _j = 0; _j < _PAGES_X; _j++)
    {
        var _page = (_i * _PAGES_X) + _j;
        var _C0 = !_j;
        var _C1 = _j == (_PAGES_X - 1);
        var _C2 = !_i;
        var _C3 = _i == (_PAGES_Y - 1);
        var _dirs = ds_grid_get(_dg_exit_dirs, _j, _i);
        var _count = bitCount(_dirs);
        var _horz = _dirs & 3;
        var _vert = _dirs & 12;
        var _x_scale = -sign_(_dirs & 2);
        var _y_scale = -sign_((_dirs & 12) == 8);
        var _tsrc = _TSRC_BASE;
        if (_PAGES == 1)
        {
            switch (_count)
            {
                case 1:
                    _tsrc += (1 + sign(_vert));
                    break;
                case 2:
                    _tsrc += (4 + sign(_vert) + (_horz && _vert));
                    break;
                case 3:
                    _tsrc += (8 + (_vert == 12));
                    break;
                case 4:
                    _tsrc += 12;
                    break;
            }
        }
        else if (_PAGES_Y == 1)
        {
            _tsrc += 16;
            if (_C0 || _C1)
            {
                if (_C0)
                {
                    _x_scale = -1;
                }
                if (_dirs)
                {
                    _tsrc++;
                    _tsrc += ((_count > 1) << 1);
                    _tsrc += ((_count > 2) << 1);
                    _tsrc += !_horz;
                }
            }
            else
            {
                _tsrc += 16;
                _tsrc += (_count > 0);
                _tsrc += (_count > 1);
            }
        }
        else if (_PAGES_X == 1)
        {
            _tsrc += 24;
            if (_C2 || _C3)
            {
                if (_C2)
                {
                    _y_scale = -1;
                }
                if (_dirs)
                {
                    _tsrc++;
                    _tsrc += ((_count > 1) << 1);
                    _tsrc += ((_count > 2) << 1);
                    _tsrc += sign(_vert);
                }
            }
            else
            {
                _tsrc += 8;
                _tsrc += (_count > 0);
                _tsrc += (_count > 1);
            }
        }
        else if (_C0 || _C1 || _C2 || _C3)
        {
            _tsrc += 40;
            if (!_j)
            {
                _x_scale = -1;
            }
            if (!_i)
            {
                _y_scale = -1;
            }
            if ((_C0 && _C2) || (_C1 && _C2) || (_C0 && _C3) || (_C1 && _C3))
            {
                _tsrc += sign(_horz);
                _tsrc += (sign(_vert) << 1);
            }
            else
            {
                _tsrc += 4;
                _tsrc += ((_C2 || _C3) << 1);
                _tsrc += sign(_dirs);
            }
        }
        var _datakey = MAP_DATAKEY1 + _RM_NAME + "_Page" + hex_str(_page);
        if (!is_undefined(ds_map_find_value(g.dm_rm, _datakey + "_TSRC")))
        {
            _tsrc = ds_map_find_value(g.dm_rm, _datakey + "_TSRC");
        }
        if (!is_undefined(ds_map_find_value(g.dm_rm, _datakey + "_ScaleX")))
        {
            _x_scale = sign_(ds_map_find_value(g.dm_rm, _datakey + "_ScaleX"));
        }
        if (!is_undefined(ds_map_find_value(g.dm_rm, _datakey + "_ScaleY")))
        {
            _y_scale = sign_(ds_map_find_value(g.dm_rm, _datakey + "_ScaleY"));
        }
        var _clm = _clm1 + _j;
        var _row = _row1 + _i;
        ds_map_set(dm_dungeon_map_rc, "_Clm" + string(_clm) + "_Row" + string(_row), _tsrc);
        var _grid_clm = ds_grid_width(g.PAUSE_MENU.dg_dngn_map);
        ds_map_set(g.dm_rm, _RM_NAME + "_Page" + hex_str(_page) + "_Map" + "_Idx", _grid_clm);
        ds_grid_resize(g.PAUSE_MENU.dg_dngn_map, _grid_clm + 1, g.PAUSE_MENU.DUNGEON_MAP_ROWS_DEFAULT);
        var _idx = 0;
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _clm);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _row);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _tsrc);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _x_scale);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _y_scale);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _RM_NAME);
        ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _page);
        if (_dirs & 12)
        {
            _dk1 = _RM_NAME + "_Page" + hex_str(_page) + "_Map" + "_Elevator" + "_Idx";
            _dk2 = "_Destination_Row_Count";
            var _k = ds_list_size(_dl_elev_shaft_exits) - 1;
            while (_k >= 0)
            {
                var _exit_name1 = ds_list_find_value(_dl_elev_shaft_exits, _k);
                var _exit_name2 = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_goto_reen"));
                _exit_name2 = string(_exit_name2);
                if (ds_map_find_value(g.dm_rm, _exit_name1 + "_Page") != _page)
                {
                }
                else
                {
                    var _dir = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_Num")) >> 4;
                    if (!(_dirs & _dir))
                    {
                    }
                    else
                    {
                        _dir = sign_(_dir & 4);
                        _count = abs(val(ds_map_find_value(g.dm_rm, _exit_name1 + _dk2)));
                        for (var _m = 1; _m < _count; _m++)
                        {
                            _row = _row1 + _i + (_m * _dir);
                            var _dk = "_Clm" + string(_clm) + "_Row" + string(_row);
                            if (!is_undefined(ds_map_find_value(dm_dungeon_map_rc, _dk)))
                            {
                                continue;
                            }
                            ds_map_set(dm_dungeon_map_rc, _dk, _TSRC_ELEV);
                            _grid_clm = ds_grid_width(g.PAUSE_MENU.dg_dngn_map);
                            var _count2 = val(ds_map_find_value(g.dm_rm, _dk1 + "_Count"));
                            ds_map_set(g.dm_rm, _dk1 + "_Count", _count2 + 1);
                            ds_map_set(g.dm_rm, _dk1 + hex_str(_count2), _grid_clm);
                            ds_grid_resize(g.PAUSE_MENU.dg_dngn_map, _grid_clm + 1, g.PAUSE_MENU.DUNGEON_MAP_ROWS_DEFAULT);
                            _idx = 0;
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _clm);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _row);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _TSRC_ELEV);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, 1);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, 1);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _RM_NAME);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, _idx++, _page);
                            ds_grid_set(g.PAUSE_MENU.dg_dngn_map, _grid_clm, 8, _exit_name1 + _exit_name2);
                        }
                    }
                }
                _k--;
            }
        }
    }
}
ds_grid_destroy(_dg_exit_dirs);
_dg_exit_dirs = undefined;
ds_list_destroy(_dl_elev_shaft_exits);
_dl_elev_shaft_exits = undefined;
for (var _i = 0; _i < 4; _i++)
{
    for (var _j = 0; _j < 16; _j++)
    {
        var _exit_num = (1 << _i << 4) + _j;
        var _exit_name1 = _RM_NAME + hex_str(_exit_num);
        if (is_undefined(ds_map_find_value(g.dm_rm, _exit_name1 + "_Type")))
        {
            break;
        }
        if (_exit_num & 192 && is_undefined(ds_map_find_value(g.dm_rm, _exit_name1 + "_Destination" + "_Row" + "_Count")))
        {
            continue;
        }
        var _exit_name2 = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_goto_reen"), "_WestA_0000");
        _rm_name = get_exit_rm_name(_exit_name2);
        if (_exit_name1 == _exit_curr || _exit_name2 == _exit_from || _rm_name == _RM_NAME || !get_dungeon_num(_rm_name) || string_pos("_OvrwA_", _exit_name2))
        {
            continue;
        }
        var _val = ds_map_find_value(g.dm_rm, _exit_name2 + "_Page" + "_x");
        if (is_undefined(_val))
        {
            continue;
        }
        _dk1 = "_Dungeon" + hex_str(_DUNGEON_NUM);
        _dk1 += _rm_name;
        _dk1 += "_Page";
        var _dk = _dk1 + hex_str(_val);
        _dk += "_Map_Clm";
        if (!is_undefined(ds_map_find_value(g.dm_rm, _dk)))
        {
            continue;
        }
        data_dungeon_2a(_exit_name2, _exit_name1);
    }
}
