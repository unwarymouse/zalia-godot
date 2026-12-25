var _arg = 0;
var _SCENE_IS_RANDOMIZED = argument[_arg++];
var _SCENE_USED = argument[_arg++];
ds_grid_clear(dg_spawn_prxm, 0);
ds_grid_resize(dg_spawn_prxm, 0, ds_grid_height(dg_spawn_prxm));
ds_grid_clear(dg_spawn_prio, 0);
ds_grid_resize(dg_spawn_prio, 0, ds_grid_height(dg_spawn_prio));
if (!_SCENE_IS_RANDOMIZED)
{
    var _dg_encoded = undefined;
    _dg_encoded = ds_grid_write(dg_spawn_prio);
    var _count0 = val(ds_map_find_value(dm_spawn, get_spawn_datakey(rm_name, "_PRIO", -1)));
    for (var _i = 0; _i < _count0; _i++)
    {
        _dg_encoded = g_Room_Start_1a(_dg_encoded, get_spawn_datakey(rm_name, "_PRIO", _i), _SCENE_IS_RANDOMIZED);
    }
    ds_grid_read(dg_spawn_prio, _dg_encoded);
    _dg_encoded = ds_grid_write(dg_spawn_prxm);
    _count0 = val(ds_map_find_value(dm_spawn, get_spawn_datakey(rm_name, "_PRXM", -1)));
    for (var _i = 0; _i < _count0; _i++)
    {
        _dg_encoded = g_Room_Start_1a(_dg_encoded, get_spawn_datakey(rm_name, "_PRXM", _i), _SCENE_IS_RANDOMIZED);
    }
    ds_grid_read(dg_spawn_prxm, _dg_encoded);
}
else
{
    var _dg_encoded = undefined;
    _dg_encoded = g_Room_Start_1c(ds_grid_write(dg_spawn_prio), "_PRIO", rm_name, _SCENE_USED);
    ds_grid_read(dg_spawn_prio, _dg_encoded);
    _dg_encoded = g_Room_Start_1c(ds_grid_write(dg_spawn_prxm), "_PRXM", rm_name, _SCENE_USED);
    ds_grid_read(dg_spawn_prxm, _dg_encoded);
    var _ITEM_COUNT_A = val(ds_map_find_value(dm_spawn, rm_name + "_Item" + "_Count"));
    if (_ITEM_COUNT_A)
    {
        var _spawn_permission = 0;
        var _spawn_permission1 = 0;
        var _position_found = 0;
        var _item_id = undefined;
        var _item_type = undefined;
        var _objver1 = undefined;
        var _objver2 = undefined;
        var _SceneRando_DEBUG1 = 0;
        var _ITEM_COUNT_B = val(ds_map_find_value(dm_spawn, _SCENE_USED + "_Item" + "_Count"));
        for (var _i = 1; _i <= _ITEM_COUNT_A; _i++)
        {
            _position_found = 0;
            var _spawn_datakey_a = ds_map_find_value(dm_spawn, rm_name + "_Item" + hex_str(_i) + "_SpawnDatakey");
            if (!is_undefined(_spawn_datakey_a))
            {
                var _obj = ds_map_find_value(dm_spawn, _spawn_datakey_a + "_obj_idx");
                if (!is_undefined(_obj))
                {
                    var _obj_name = object_get_name(_obj);
                    var _ver = val(ds_map_find_value(dm_spawn, _spawn_datakey_a + "_Version"));
                    _objver1 = _obj_name + hex_str(_ver);
                    var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
                    var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
                    var _spawn_xl = 0;
                    var _spawn_yt = 0;
                    if (_ITEM_COUNT_B)
                    {
                        var _path_conditions_id_a = ds_map_find_value(dm_spawn, _spawn_datakey_a + "_Path" + "_Conditions" + "_ID");
                        if (!is_undefined(_path_conditions_id_a))
                        {
                            for (var _j = 1; _j <= _ITEM_COUNT_B; _j++)
                            {
                                var _spawn_datakey_b = ds_map_find_value(dm_spawn, _SCENE_USED + "_Item" + hex_str(_j) + "_SpawnDatakey");
                                if (!is_undefined(_spawn_datakey_b))
                                {
                                    var _path_conditions_id_b = ds_map_find_value(dm_spawn, _spawn_datakey_b + "_Path" + "_Conditions" + "_ID");
                                    if (!is_undefined(_path_conditions_id_b) && _path_conditions_id_a == _path_conditions_id_b)
                                    {
                                        var _x = ds_map_find_value(dm_spawn, _spawn_datakey_b + "_x");
                                        var _y = ds_map_find_value(dm_spawn, _spawn_datakey_b + "_y");
                                        if (!is_undefined(_x) && !is_undefined(_y))
                                        {
                                            _spawn_xl = _x;
                                            _spawn_yt = _y;
                                            _position_found = 1;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (!_position_found)
                    {
                        var _datakey0 = _SCENE_USED + "_Safe" + "_Item" + "_Position";
                        var _POSITION_COUNT = val(ds_map_find_value(global.dm_scene_rando, _datakey0 + "_Count"));
                        for (var _j = 1; _j <= _POSITION_COUNT; _j++)
                        {
                            if (_j == _i || _j == _POSITION_COUNT)
                            {
                                var _x = ds_map_find_value(global.dm_scene_rando, _SCENE_USED + "_Safe" + "_Item" + "_Position" + hex_str(_j) + "_XC");
                                var _y = ds_map_find_value(global.dm_scene_rando, _SCENE_USED + "_Safe" + "_Item" + "_Position" + hex_str(_j) + "_YC");
                                if (!is_undefined(_x) && !is_undefined(_y))
                                {
                                    _spawn_xl = _x - (_w >> 1);
                                    _spawn_yt = _y - (_h >> 1);
                                }
                                break;
                            }
                        }
                    }
                    var _spawn_xc = _spawn_xl + (_w >> 1);
                    var _spawn_yc = _spawn_yt + (_h >> 1);
                    if (_SceneRando_DEBUG1)
                    {
                        show_debug_message("SceneRando Item-C. _SCENE_USED '" + _SCENE_USED + "', rm_name '" + rm_name + "', _spawn_datakey_a '" + _spawn_datakey_a + "', _obj_name '" + _obj_name + "', ");
                    }
                    _item_id = ds_map_find_value(dm_spawn, _spawn_datakey_a + "_Item" + "_ID" + "_Randomized");
                    if (!is_undefined(_item_id))
                    {
                        _item_type = ds_map_find_value(dm_spawn, _item_id + "_Item" + "_Type");
                        if (!is_undefined(_item_type))
                        {
                            _obj = val(ds_map_find_value(dm_ITEM, _item_type + "_Object"));
                            _ver = val(ds_map_find_value(dm_spawn, _item_id + "_Version"), 1);
                            _obj_name = object_get_name(_obj);
                            _objver2 = _obj_name + hex_str(_ver);
                            var _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
                            _w = _val;
                            _spawn_xl = _spawn_xc - (_w >> 1);
                            _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
                            _spawn_yt = (_spawn_yt + _h) - _val;
                            _h = _val;
                            _spawn_yc = _spawn_yt + (_h >> 1);
                            if (_SceneRando_DEBUG1)
                            {
                                show_debug_message("SceneRando Item-D. _SCENE_USED '" + _SCENE_USED + "', rm_name '" + rm_name + "', _spawn_datakey_a '" + _spawn_datakey_a + "', _obj_name '" + _obj_name + "', _item_id '" + _item_id + "', _item_type '" + _item_type + "'");
                            }
                        }
                    }
                    var _respawn_type = val(ds_map_find_value(dm_go_prop, _objver1 + "_Respawn"));
                    _spawn_permission1 = val(ds_map_find_value(dm_spawn, _spawn_datakey_a + "_Spawn_Permission"));
                    if (_respawn_type == 3 && _spawn_permission1 != -1)
                    {
                        ds_map_set(dm_spawn, _spawn_datakey_a + "_Spawn_Permission", 1);
                    }
                    _spawn_permission = val(ds_map_find_value(dm_spawn, _spawn_datakey_a + "_Spawn_Permission"));
                    var _idx1 = ds_grid_width(dg_spawn_prio);
                    ds_grid_resize(dg_spawn_prio, _idx1 + 1, ds_grid_height(dg_spawn_prio));
                    var _idx = 0;
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_datakey_a);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _obj);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _obj_name);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _ver);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_xl);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_xc);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_yt);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_yc);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _w);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _w >> 1);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _h);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _h >> 1);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _respawn_type);
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, val(ds_map_find_value(f.dm_quests, get_defeated_dk() + _spawn_datakey_a)));
                    ds_grid_set(dg_spawn_prio, _idx1, _idx++, _spawn_permission);
                }
            }
        }
    }
}
