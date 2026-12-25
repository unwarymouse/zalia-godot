var _dm = ds_map_create();
var _section_count_x_MAX = 4;
var _section_count_x_MIN = 1;
var _section_count_y_MAX = 4;
var _section_count_y_MIN = 1;
var _SCENE_COUNT = val(ds_map_find_value(g.dm_rm, "_PalcA__Rm_Count"));
ds_map_set(_dm, "_Scene_Count", _SCENE_COUNT);
var _scenes_placed_count = 0;
var _dl_scenes_placed = ds_list_create();
var _dl_scene_rc = ds_list_create();
var _dl_branch_dirs = ds_list_create();
var _scene_num0 = 0;
var _scene_num1 = 0;
var _map_clm0 = 0;
var _map_row0 = 0;
var _map_clm1 = 0;
var _map_row1 = 0;
while (_scenes_placed_count < _SCENE_COUNT)
{
    var _section_count_x1 = 1;
    _section_count_x1 += (irandom(255) != 0);
    _section_count_x1 += (irandom(7) < 7);
    _section_count_x1 += (irandom(7) < 7);
    _section_count_x1 = clamp(_section_count_x1, _section_count_x_MIN, _section_count_x_MAX);
    var _section_count_y1 = 1;
    _section_count_y1 += !irandom(63 - (32 * (_section_count_x1 < 3)));
    _section_count_y1 += !irandom(95 - (32 * (_section_count_x1 < 3)));
    _section_count_y1 += !irandom(127 - (32 * (_section_count_x1 < 3)));
    _section_count_y1 = clamp(_section_count_y1, _section_count_y_MIN, _section_count_y_MAX);
    _section_count_x1 = 4;
    _section_count_y1 = 1;
    ds_list_clear(_dl_scenes_placed);
    for (_i = 0; _i < (_scenes_placed_count + 1); _i++)
    {
        ds_list_add(_dl_scenes_placed, _i);
    }
    ds_list_shuffle(_dl_scenes_placed);
    var _exit_dir = -1;
    if (!_scenes_placed_count)
    {
        _exit_dir = choose(1, 2);
    }
    var _i = ds_list_size(_dl_scenes_placed) - 1;
    while (_i >= 0)
    {
        ds_list_clear(_dl_branch_dirs);
        _scene_num0 = ds_list_find_value(_dl_scenes_placed, _i);
        var _dk0 = "_Scene" + hex_str(_scene_num0) + "_Exit";
        for (var _j = 0; _j < 4; _j++)
        {
            var _dir = 1 << _j;
            if (is_undefined(ds_map_find_value(_dm, _dk0 + hex_str(_dir))))
            {
                ds_list_add(_dl_branch_dirs, _dir);
            }
        }
        if (ds_list_size(_dl_branch_dirs))
        {
            ds_list_clear(_dl_scene_rc);
            var _section_count_x0 = val(ds_map_find_value(_dm, "_Scene" + hex_str(_scene_num0) + "_Section" + "_Count" + "_X"));
            var _section_count_y0 = val(ds_map_find_value(_dm, "_Scene" + hex_str(_scene_num0) + "_Section" + "_Count" + "_Y"));
            for (_j = 0; _j < _section_count_x0; _j++)
            {
                for (var _k = 0; _k < _section_count_y0; _k++)
                {
                    var _clm0 = val(ds_map_find_value(_dm, "_Scene" + hex_str(_scene_num0) + "_Section" + hex_str(_j) + hex_str(_k) + "_Map" + "_Clm"));
                    var _row0 = val(ds_map_find_value(_dm, "_Scene" + hex_str(_scene_num0) + "_Section" + hex_str(_j) + hex_str(_k) + "_Map" + "_Row"));
                    ds_list_add(_dl_scene_rc, _clm0 * _row0);
                }
            }
            ds_list_shuffle(_dl_branch_dirs);
            var _j = ds_list_size(_dl_branch_dirs) - 1;
            while (_j >= 0)
            {
                var _dir = ds_list_find_value(_dl_branch_dirs, _j);
                switch (_dir)
                {
                    case 1:
                        var _row_offset0 = -(_section_count_y1 - 1);
                        _row_offset0 += irandom((_section_count_y0 - 1) + (_section_count_y1 - 1));
                        var _clms1 = _section_count_x1 + 2;
                        var _rows1 = _section_count_y1 + 2;
                        _map_clm1 = _map_clm0 + (_section_count_x0 - 1);
                        _map_row1 = (_map_row0 + _row_offset0) - 1;
                        var _k, _m;
                        for (_k = 0; _k < _clms1; _k++)
                        {
                            for (_m = 0; _m < _rows1; _m++)
                            {
                                if (inRange(_k, 1, _clms1 - 2) && inRange(_m, 1, _rows1 - 2))
                                {
                                    var _map_clm2 = _map_clm1 + _k;
                                    var _map_row2 = _map_row1 + _m;
                                    if (ds_list_find_index(_dl_scene_rc, _map_clm2 * _map_row2) == -1)
                                    {
                                        if (!is_undefined(ds_map_find_value(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene")))
                                        {
                                            _k = _clms1;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        if (_k == _clms1 && _m == _rows1)
                        {
                            _exit_dir = _dir;
                            _map_clm1 = _map_clm0 + _section_count_x0;
                            _map_row1 = _map_row0 + _row_offset0;
                        }
                        break;
                    case 2:
                        var _row_offset0 = -(_section_count_y1 - 1);
                        _row_offset0 += irandom((_section_count_y0 - 1) + (_section_count_y1 - 1));
                        var _clms1 = _section_count_x1 + 2;
                        var _rows1 = _section_count_y1 + 2;
                        _map_clm1 = _map_clm0 - (_section_count_x1 + 1);
                        _map_row1 = (_map_row0 + _row_offset0) - 1;
                        var _k, _m;
                        for (_k = 0; _k < _clms1; _k++)
                        {
                            for (_m = 0; _m < _rows1; _m++)
                            {
                                if (inRange(_k, 1, _clms1 - 2) && inRange(_m, 1, _rows1 - 2))
                                {
                                    var _map_clm2 = _map_clm1 + _k;
                                    var _map_row2 = _map_row1 + _m;
                                    if (ds_list_find_index(_dl_scene_rc, _map_clm2 * _map_row2) == -1)
                                    {
                                        if (!is_undefined(ds_map_find_value(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene")))
                                        {
                                            _k = _clms1;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        if (_k == _clms1 && _m == _rows1)
                        {
                            _exit_dir = _dir;
                            _map_clm1 = _map_clm0 - _section_count_x1;
                            _map_row1 = _map_row0 + _row_offset0;
                        }
                        break;
                    case 4:
                        var _clm_offset0 = -(_section_count_x1 - 1);
                        _clm_offset0 += irandom((_section_count_x0 - 1) + (_section_count_x1 - 1));
                        var _clms1 = _section_count_x1 + 2;
                        var _rows1 = _section_count_y1 + 2;
                        _map_clm1 = (_map_clm0 + _clm_offset0) - 1;
                        _map_row1 = _map_row0 + _section_count_y0;
                        var _k, _m;
                        for (_k = 0; _k < _clms1; _k++)
                        {
                            for (_m = 0; _m < _rows1; _m++)
                            {
                                if (inRange(_k, 1, _clms1 - 2) && inRange(_m, 1, _rows1 - 2))
                                {
                                    var _map_clm2 = _map_clm1 + _k;
                                    var _map_row2 = _map_row1 + _m;
                                    if (ds_list_find_index(_dl_scene_rc, _map_clm2 * _map_row2) == -1)
                                    {
                                        if (!is_undefined(ds_map_find_value(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene")))
                                        {
                                            _k = _clms1;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        if (_k == _clms1 && _m == _rows1)
                        {
                            _exit_dir = _dir;
                            _map_clm1 = _map_clm0 + _clm_offset0;
                            _map_row1 = _map_row0 + _section_count_y0 + 1;
                        }
                        break;
                    case 8:
                        var _clm_offset0 = -(_section_count_x1 - 1);
                        _clm_offset0 += irandom((_section_count_x0 - 1) + (_section_count_x1 - 1));
                        var _clms1 = _section_count_x1 + 2;
                        var _rows1 = _section_count_y1 + 2;
                        _map_clm1 = (_map_clm0 + _clm_offset0) - 1;
                        _map_row1 = _map_row0 - 2 - _section_count_y1;
                        var _k, _m;
                        for (_k = 0; _k < _clms1; _k++)
                        {
                            for (_m = 0; _m < _rows1; _m++)
                            {
                                if (inRange(_k, 1, _clms1 - 2) && inRange(_m, 1, _rows1 - 2))
                                {
                                    var _map_clm2 = _map_clm1 + _k;
                                    var _map_row2 = _map_row1 + _m;
                                    if (ds_list_find_index(_dl_scene_rc, _map_clm2 * _map_row2) == -1)
                                    {
                                        if (!is_undefined(ds_map_find_value(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene")))
                                        {
                                            _k = _clms1;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                        if (_k == _clms1 && _m == _rows1)
                        {
                            _exit_dir = _dir;
                            _map_clm1 = _map_clm0 + _clm_offset0;
                            _map_row1 = _map_row0 - 2 - (_section_count_y1 - 1);
                        }
                        break;
                }
                if (_exit_dir != -1)
                {
                    _i = -1;
                    break;
                }
                _j--;
            }
        }
        _i--;
    }
    if (_exit_dir == -1)
    {
        break;
    }
    if (_map_clm1 < 0 || _map_row1 < 0)
    {
        for (_i = 0; _i < _scenes_placed_count; _i++)
        {
            var _dk0 = "_Scene" + hex_str(_i) + "_Section";
            var _section_count_x0 = val(ds_map_find_value(_dm, _dk0 + "_Count" + "_X"));
            var _section_count_y0 = val(ds_map_find_value(_dm, _dk0 + "_Count" + "_Y"));
            for (var _j = 0; _j < _section_count_x0; _j++)
            {
                for (var _k = 0; _k < _section_count_y0; _k++)
                {
                    var _dk1 = _dk0 + hex_str(_j) + hex_str(_k);
                    if (_map_clm1 < 0)
                    {
                        ds_map_set(_dm, _dk1 + "_Map" + "_Clm", val(ds_map_find_value(_dm, _dk1 + "_Map" + "_Clm")) + abs(_map_clm1));
                    }
                    if (_map_row1 < 0)
                    {
                        ds_map_set(_dm, _dk1 + "_Map" + "_Row", val(ds_map_find_value(_dm, _dk1 + "_Map" + "_Row")) + abs(_map_row1));
                    }
                }
            }
        }
        if (_map_clm1 < 0)
        {
            _map_clm1 = 0;
        }
        if (_map_row1 < 0)
        {
            _map_row1 = 0;
        }
    }
    ds_map_set(_dm, "_Scene" + hex_str(_scene_num1) + "_Section" + "_Count" + "_X", _section_count_x1);
    ds_map_set(_dm, "_Scene" + hex_str(_scene_num1) + "_Section" + "_Count" + "_Y", _section_count_y1);
    for (_i = 0; _i < _section_count_x1; _i++)
    {
        for (var _j = 0; _j < _section_count_y1; _j++)
        {
            var _map_clm2 = _map_clm1 + _i;
            var _map_row2 = _map_row1 + _j;
            ds_map_set(_dm, "_Scene" + hex_str(_scene_num1) + "_Section" + hex_str(_i) + hex_str(_j) + "_Map" + "_Clm", _map_clm2);
            ds_map_set(_dm, "_Scene" + hex_str(_scene_num1) + "_Section" + hex_str(_i) + hex_str(_j) + "_Map" + "_Row", _map_row2);
            ds_map_set(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene", _scene_num1);
            ds_map_set(_dm, "_Map_Clm" + hex_str(_map_clm2) + "_Row" + hex_str(_map_row2) + "_Scene" + "_Section", hex_str(_i) + hex_str(_j));
        }
    }
    _map_clm0 = _map_clm1;
    _map_row0 = _map_row1;
    _scene_num0 = _scene_num1;
    _scene_num1 = ++_scenes_placed_count;
}
ds_map_copy(global.DungeonLayoutRandoTesting_dm, _dm);
ds_map_destroy(_dm);
_dm = undefined;
ds_list_destroy(_dl_scenes_placed);
_dl_scenes_placed = undefined;
ds_list_destroy(_dl_scene_rc);
_dl_scene_rc = undefined;
ds_list_destroy(_dl_branch_dirs);
_dl_branch_dirs = undefined;
