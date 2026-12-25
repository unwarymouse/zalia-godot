var _arg = 0;
var _SCENE_IS_RANDOMIZED = argument[_arg++];
var _SCENE_USED = argument[_arg++];
var _RESPAWN_TYPE = 3;
var _EXIT_NAME1 = _SCENE_USED + strR(f.reen, string_length("_WestA_") + 2 + 1);
var _GRID_H = ds_grid_height(dg_spawn_prio);
var _DIST1 = 48;
var _DIST2 = 28;
var _DIST3 = 32;
set_rm_brightness(0);
if (mod_RM_BRIGHTNESS_SYS)
{
    if (mod_RM_BRIGHTNESS_SYS == 2 && f.items & 1)
    {
        set_rm_brightness(rm_brightness + 1);
    }
    if (is_undefined(ds_map_find_value(dm_rm, rm_name + "_DarkRoom")) || ds_map_find_value(dm_rm, rm_name + "_DarkRoom") == -1)
    {
        set_rm_brightness(RM_BRIGHTNESS_MAX);
    }
    if (rm_brightness < RM_BRIGHTNESS_MAX)
    {
        if (!_SCENE_IS_RANDOMIZED)
        {
            var _spawn_count = ds_grid_width(dg_spawn_prio);
            var _i = _spawn_count - 1;
            while (_i >= 0)
            {
                var _spawn_datakey = ds_grid_get(dg_spawn_prio, _i, 0);
                var _obj = ds_grid_get(dg_spawn_prio, _i, 1);
                var _obj_name = ds_grid_get(dg_spawn_prio, _i, 2);
                var _ver = ds_grid_get(dg_spawn_prio, _i, 3);
                var _spawn_permission = ds_grid_get(dg_spawn_prio, _i, 14);
                if (is_undefined(_spawn_datakey) || !_spawn_permission)
                {
                }
                else
                {
                    var _val = ds_map_find_value(dm_spawn, _spawn_datakey + "_Qualified" + "_Quest" + "_Nums");
                    if (is_undefined(_val) || !is_string(_val) || string_pos(hex_str(f.quest_num), _val))
                    {
                        var _objver1 = _obj_name + hex_str(_ver);
                        var _val1 = val(ds_map_find_value(dm_go_prop, _objver1 + "_Brightness"));
                        var _val2 = ds_map_find_value(dm_spawn, _spawn_datakey + "_Brightness");
                        _val = val(_val2, _val1);
                        if (_val)
                        {
                            if (!is_ancestor(_obj, 218) || val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Lit")))
                            {
                                set_rm_brightness(rm_brightness + _val);
                                if (rm_brightness >= RM_BRIGHTNESS_MAX)
                                {
                                    break;
                                }
                            }
                        }
                    }
                }
                _i--;
            }
        }
        else
        {
            var _dg_spawn = ds_grid_create(0, _GRID_H);
            var _unlit_torch_count = 0;
            var _count2 = 0;
            var _spawn_count = val(ds_map_find_value(dm_spawn, get_spawn_datakey(rm_name, "_PRIO", -1)));
            for (var _i = 0; _i < _spawn_count; _i++)
            {
                var _spawn_datakey = get_spawn_datakey(rm_name, "_PRIO", _i);
                var _obj = ds_map_find_value(dm_spawn, _spawn_datakey + "_obj_idx");
                if (!is_undefined(_obj) && is_ancestor(_obj, 218))
                {
                    var _obj_name = object_get_name(_obj);
                    var _ver = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Version"), 1);
                    var _objver1 = _obj_name + hex_str(_ver);
                    var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 8);
                    var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
                    var _w_ = _w >> 1;
                    var _h_ = _h >> 1;
                    var _spawn_xl = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_x"));
                    _spawn_xl = clamp(_spawn_xl, _DIST1, rm_w - _DIST1 - _w);
                    var _spawn_yt = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_y"));
                    _spawn_yt = clamp(_spawn_yt, 16, rm_h - 48 - _h);
                    _spawn_xl = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_x")) << 3;
                    _spawn_yt = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_y")) << 3;
                    switch (exit_enter.side)
                    {
                        case 0:
                            _spawn_xl -= (12 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 1:
                            _spawn_xl -= (_DIST1 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 2:
                            _spawn_xl += (_DIST1 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 4:
                            _spawn_xl += 4;
                            _spawn_yt -= (_DIST3 * _count2);
                            break;
                        case 8:
                            _spawn_xl += 4;
                            _spawn_yt += (_DIST3 * _count2);
                            break;
                    }
                    _count2++;
                    var _defeated_count = val(ds_map_find_value(f.dm_quests, get_defeated_dk() + _spawn_datakey));
                    var _respawn_type = val(ds_map_find_value(dm_go_prop, _objver1 + "_Respawn"));
                    var _spawn_permission = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Spawn_Permission"));
                    if (_respawn_type == 3 && _spawn_permission != -1)
                    {
                        ds_map_set(dm_spawn, _spawn_datakey + "_Spawn_Permission", 1);
                    }
                    _spawn_permission = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Spawn_Permission"));
                    if (val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Lit")) || _unlit_torch_count < (RM_BRIGHTNESS_MAX - rm_brightness))
                    {
                        var _idx0 = ds_grid_width(_dg_spawn);
                        ds_grid_resize(_dg_spawn, _idx0 + 1, _GRID_H);
                        var _idx1 = -1;
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_datakey);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _obj);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _obj_name);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _ver);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_xl);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_xl + _w_);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_yt);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_yt + _h_);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _w);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _w_);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _h);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _h_);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _respawn_type);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _defeated_count);
                        ds_grid_set(_dg_spawn, _idx0, ++_idx1, _spawn_permission);
                        if (val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Lit")))
                        {
                            set_rm_brightness(rm_brightness + 1);
                        }
                        else
                        {
                            _unlit_torch_count++;
                        }
                    }
                    if (rm_brightness >= RM_BRIGHTNESS_MAX)
                    {
                        break;
                    }
                }
            }
            _spawn_count = ds_grid_width(dg_spawn_prio);
            for (var _i = 0; _i < _spawn_count; _i++)
            {
                var _obj = ds_grid_get(dg_spawn_prio, _i, 1);
                if (!is_ancestor(_obj, 218))
                {
                    var _idx0 = ds_grid_width(_dg_spawn);
                    ds_grid_resize(_dg_spawn, _idx0 + 1, _GRID_H);
                    for (var _j = 0; _j < _GRID_H; _j++)
                    {
                        ds_grid_set(_dg_spawn, _idx0, _j, ds_grid_get(dg_spawn_prio, _i, _j));
                    }
                }
            }
            ds_grid_copy(dg_spawn_prio, _dg_spawn);
            ds_grid_destroy(_dg_spawn);
            _dg_spawn = undefined;
        }
    }
}
else if (dungeon_num || f.items & 1)
{
    set_rm_brightness(RM_BRIGHTNESS_MAX);
}
if (!rm_brightness)
{
    if (rm_name == "_WestA_07" || rm_name == "_WestA_2D" || rm_name == "_EastA_08" || rm_name == "_PalcA_03" || rm_name == "_PalcA_07" || rm_name == "_PalcA_08" || rm_name == "_PalcA_0A")
    {
        if (_SCENE_IS_RANDOMIZED || (global.EnemyRando_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method"))))
        {
            var _spawn_count = ds_grid_width(dg_spawn_prio);
            for (var _i = 0; _i < _spawn_count; _i++)
            {
                var _spawn_datakey = ds_grid_get(dg_spawn_prio, _i, 0);
                var _obj = ds_grid_get(dg_spawn_prio, _i, 1);
                if (is_ancestor(_obj, 218) && !val(ds_map_find_value(dm_spawn, _spawn_datakey + "_Lit")))
                {
                    ds_map_set(dm_spawn, _spawn_datakey + "_Lit", 1);
                    ds_grid_set(dg_spawn_prio, _i, 14, 1);
                    set_rm_brightness(rm_brightness + 1);
                    if (rm_brightness >= RM_BRIGHTNESS_MAX)
                    {
                        break;
                    }
                }
            }
            if (!rm_brightness)
            {
                var _obj = 219;
                var _obj_name = object_get_name(_obj);
                var _ver = 1;
                var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 8);
                var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
                var _w_ = _w >> 1;
                var _h_ = _h >> 1;
                var _count2 = 0;
                _spawn_count = val(ds_map_find_value(dm_spawn, get_spawn_datakey(rm_name, "_PRIO", -1)));
                var _count1 = RM_BRIGHTNESS_MAX - rm_brightness;
                for (var _i = 0; _i < _count1; _i++)
                {
                    var _idx0 = ds_grid_width(dg_spawn_prio);
                    ds_grid_resize(dg_spawn_prio, _idx0 + 1, _GRID_H);
                    var _spawn_datakey = rm_name + "_PRIO" + hex_str(_spawn_count + _i);
                    ds_map_set(dm_spawn, _spawn_datakey + "_Spawn_Permission", 1);
                    ds_map_set(dm_spawn, _spawn_datakey + "_Lit", 1);
                    var _spawn_xl = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_x")) << 3;
                    var _spawn_yt = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_y")) << 3;
                    switch (exit_enter.side)
                    {
                        case 0:
                            _spawn_xl -= (12 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 1:
                            _spawn_xl -= (_DIST1 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 2:
                            _spawn_xl += (_DIST1 + (_DIST2 * _count2));
                            _spawn_yt += 8;
                            break;
                        case 4:
                            _spawn_xl += 4;
                            _spawn_yt -= (_DIST3 * _count2);
                            break;
                        case 8:
                            _spawn_xl += 4;
                            _spawn_yt += (_DIST3 * _count2);
                            break;
                    }
                    _count2++;
                    var _idx1 = -1;
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_datakey);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _obj);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _obj_name);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _ver);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_xl);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_xl + _w_);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_yt);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_yt + _h_);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _w);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _w_);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _h);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _h_);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _RESPAWN_TYPE);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, 0);
                    ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, 1);
                }
            }
        }
    }
}
if (!rm_brightness && _SCENE_IS_RANDOMIZED)
{
    var _scene_has_torches = 0;
    var _spawn_count = ds_grid_width(dg_spawn_prio);
    for (var _i = 0; _i < _spawn_count; _i++)
    {
        if (is_ancestor(ds_grid_get(dg_spawn_prio, _i, 1), 218))
        {
            _scene_has_torches = 1;
            break;
        }
    }
    if (!_scene_has_torches)
    {
        var _obj = 219;
        var _obj_name = object_get_name(_obj);
        var _ver = 1;
        var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 8);
        var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
        var _w_ = _w >> 1;
        var _h_ = _h >> 1;
        var _count2 = 0;
        _spawn_count = val(ds_map_find_value(dm_spawn, get_spawn_datakey(rm_name, "_PRIO", -1)));
        var _count1 = RM_BRIGHTNESS_MAX - rm_brightness;
        for (var _i = 0; _i < _count1; _i++)
        {
            var _idx0 = ds_grid_width(dg_spawn_prio);
            ds_grid_resize(dg_spawn_prio, _idx0 + 1, _GRID_H);
            var _spawn_datakey = rm_name + "_PRIO" + hex_str(_spawn_count + _i);
            ds_map_set(dm_spawn, _spawn_datakey + "_Spawn_Permission", 1);
            var _spawn_xl = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_x")) << 3;
            var _spawn_yt = val(ds_map_find_value(dm_rm, _EXIT_NAME1 + "_Spawn_y")) << 3;
            switch (exit_enter.side)
            {
                case 0:
                    _spawn_xl -= (12 + (_DIST2 * _count2));
                    _spawn_yt += 8;
                    break;
                case 1:
                    _spawn_xl -= (_DIST1 + (_DIST2 * _count2));
                    _spawn_yt += 8;
                    break;
                case 2:
                    _spawn_xl += (_DIST1 + (_DIST2 * _count2));
                    _spawn_yt += 8;
                    break;
                case 4:
                    _spawn_xl += 4;
                    _spawn_yt -= (_DIST3 * _count2);
                    break;
                case 8:
                    _spawn_xl += 4;
                    _spawn_yt += (_DIST3 * _count2);
                    break;
            }
            _count2++;
            var _idx1 = -1;
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_datakey);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _obj);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _obj_name);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _ver);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_xl);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_xl + _w_);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_yt);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _spawn_yt + _h_);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _w);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _w_);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _h);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _h_);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, _RESPAWN_TYPE);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, 0);
            ds_grid_set(dg_spawn_prio, _idx0, ++_idx1, 1);
        }
    }
}
