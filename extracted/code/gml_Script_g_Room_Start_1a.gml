var _arg = 0;
var _dg_encoded = argument[_arg++];
var _SPAWN_DATAKEY = argument[_arg++];
var _SCENE_IS_RANDOMIZED = argument[_arg++];
var _obj = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_obj_idx"));
if (!_obj)
{
    return _dg_encoded;
}
var _spawn_permission = 0;
var _spawn_permission1 = 0;
var _item_id = undefined;
var _item_type = undefined;
var _objver1 = undefined;
var _objver2 = undefined;
var _dg = ds_grid_create(0, 0);
ds_grid_read(_dg, _dg_encoded);
var _obj_name = object_get_name(_obj);
var _ver = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_Version"));
_objver1 = _obj_name + hex_str(_ver);
var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
var _w_ = _w >> 1;
var _h_ = _h >> 1;
var _spawn_xl = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_x"));
var _spawn_yt = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_y"));
var _spawn_xc = _spawn_xl + _w_;
var _spawn_yc = _spawn_yt + _h_;
var _defeated_count = val(ds_map_find_value(f.dm_quests, get_defeated_dk() + _SPAWN_DATAKEY));
var _respawn_type = val(ds_map_find_value(dm_go_prop, _objver1 + "_Respawn"));
_spawn_permission1 = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission"));
if (_respawn_type == 3 && _spawn_permission1 != -1)
{
    ds_map_set(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission", 1);
}
_spawn_permission = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission"));
if (!_SCENE_IS_RANDOMIZED)
{
    _item_id = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_Item" + "_ID" + "_Randomized"));
    if (is_string(_item_id))
    {
        _item_type = val(ds_map_find_value(dm_spawn, _item_id + "_Item" + "_Type"));
        if (is_string(_item_type))
        {
            _obj = val(ds_map_find_value(dm_ITEM, _item_type + "_Object"));
            _ver = val(ds_map_find_value(dm_spawn, _item_id + "_Version"), 1);
            _obj_name = object_get_name(_obj);
            _objver2 = _obj_name + hex_str(_ver);
            var _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
            _w = _val;
            _w_ = _w >> 1;
            _spawn_xl = _spawn_xc - _w_;
            _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
            _spawn_yt = (_spawn_yt + _h) - _val;
            _h = _val;
            _h_ = _h >> 1;
            _spawn_yc = _spawn_yt + _h_;
        }
    }
    else if (global.EnemyRando_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method")))
    {
        switch (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method")))
        {
            default:
                _objver2 = ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + _SPAWN_DATAKEY + "_OBJVER" + "_Randomized");
                break;
            case 2:
                _objver2 = ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Type" + _objver1 + "_OBJVER" + "_Randomized");
                break;
        }
        if (!is_undefined(_objver2))
        {
            var _len = string_length(_objver2);
            var _val1 = string_copy(_objver2, 1, _len - 2);
            var _val2 = ds_map_find_value(dm_go_prop, _val1 + "_Object" + "_Idx");
            if (!is_undefined(_val2))
            {
                var _SCENE_USED;
                if (global.SceneRando_enabled)
                {
                    _SCENE_USED = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + rm_name), rm_name);
                }
                else
                {
                    _SCENE_USED = rm_name;
                }
                if (_SCENE_USED != val(ds_map_find_value(g.dm_rm, "NabooruQuest_RM_NAME")) || !isVal(_val2, 62, 63, 72))
                {
                    if (cam_xl_range() || !isVal(_val2, 125, 128))
                    {
                        _obj = _val2;
                        _obj_name = _val1;
                        _ver = string_copy(_objver2, _len - 1, 2);
                        _ver = str_hex(_ver);
                        var _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
                        _w = _val;
                        _w_ = _w >> 1;
                        _spawn_xl = _spawn_xc - _w_;
                        _val = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
                        _spawn_yt = (_spawn_yt + _h) - _val;
                        _h = _val;
                        _h_ = _h >> 1;
                        _spawn_yc = _spawn_yt + _h_;
                        if (_obj == 90)
                        {
                            _spawn_yt -= 16;
                            _spawn_yc = _spawn_yt + _h_;
                        }
                        ds_map_set(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission", _spawn_permission1);
                        _respawn_type = val(ds_map_find_value(dm_go_prop, _objver2 + "_Respawn"));
                        if (_respawn_type == 3)
                        {
                            ds_map_set(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission", 1);
                        }
                        _spawn_permission = val(ds_map_find_value(dm_spawn, _SPAWN_DATAKEY + "_Spawn_Permission"));
                    }
                }
            }
        }
    }
}
var _idx1 = ds_grid_width(_dg);
ds_grid_resize(_dg, _idx1 + 1, ds_grid_height(_dg));
var _idx = 0;
ds_grid_set(_dg, _idx1, _idx++, _SPAWN_DATAKEY);
ds_grid_set(_dg, _idx1, _idx++, _obj);
ds_grid_set(_dg, _idx1, _idx++, _obj_name);
ds_grid_set(_dg, _idx1, _idx++, _ver);
ds_grid_set(_dg, _idx1, _idx++, _spawn_xl);
ds_grid_set(_dg, _idx1, _idx++, _spawn_xc);
ds_grid_set(_dg, _idx1, _idx++, _spawn_yt);
ds_grid_set(_dg, _idx1, _idx++, _spawn_yc);
ds_grid_set(_dg, _idx1, _idx++, _w);
ds_grid_set(_dg, _idx1, _idx++, _w_);
ds_grid_set(_dg, _idx1, _idx++, _h);
ds_grid_set(_dg, _idx1, _idx++, _h_);
ds_grid_set(_dg, _idx1, _idx++, _respawn_type);
ds_grid_set(_dg, _idx1, _idx++, _defeated_count);
ds_grid_set(_dg, _idx1, _idx++, _spawn_permission);
_dg_encoded = ds_grid_write(_dg);
ds_grid_destroy(_dg);
_dg = undefined;
return _dg_encoded;
