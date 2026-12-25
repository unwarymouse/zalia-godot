var _arg = 0;
var _dg_encoded = argument[_arg++];
var _SPAWN_TYPE = argument[_arg++];
var _SCENE_NAME_A = argument[_arg++];
var _SCENE_NAME_B = argument[_arg++];
var _spawn_permission = 0;
var _spawn_permission1 = 0;
var _objver1 = undefined;
var _objver2 = undefined;
var _dl_avail_spawn_dk = ds_list_create();
var _ENEMY_RANDO_METHOD = val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method"));
var _count0 = val(ds_map_find_value(dm_spawn, get_spawn_datakey(_SCENE_NAME_B, _SPAWN_TYPE, -1)));
for (var _i = 0; _i < _count0; _i++)
{
    var _spawn_datakey = get_spawn_datakey(_SCENE_NAME_B, _SPAWN_TYPE, _i);
    var _obj = val(ds_map_find_value(dm_spawn, _spawn_datakey + "_obj_idx"));
    if (g_Room_Start_1b(_obj))
    {
        _dg_encoded = g_Room_Start_1a(_dg_encoded, _spawn_datakey, 1);
    }
    else if (g_Room_Start_1d(_obj))
    {
        ds_list_add(_dl_avail_spawn_dk, _spawn_datakey);
    }
}
var _dg = ds_grid_create(0, 0);
ds_grid_read(_dg, _dg_encoded);
_count0 = val(ds_map_find_value(dm_spawn, get_spawn_datakey(_SCENE_NAME_A, _SPAWN_TYPE, -1)));
_count0 = min(_count0, ds_list_size(_dl_avail_spawn_dk));
for (var _i = 0; _i < _count0; _i++)
{
    var _spawn_datakey1 = get_spawn_datakey(_SCENE_NAME_A, _SPAWN_TYPE, _i);
    var _spawn_datakey2 = ds_list_find_value(_dl_avail_spawn_dk, _i);
    var _obj = val(ds_map_find_value(dm_spawn, _spawn_datakey1 + "_obj_idx"));
    if (_obj && g_Room_Start_1d(_obj))
    {
        var _obj_name = object_get_name(_obj);
        var _ver = val(ds_map_find_value(dm_spawn, _spawn_datakey1 + "_Version"));
        _objver1 = _obj_name + hex_str(_ver);
        if (global.EnemyRando_enabled && _ENEMY_RANDO_METHOD)
        {
            switch (_ENEMY_RANDO_METHOD)
            {
                default:
                    _objver2 = ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + _spawn_datakey1 + "_OBJVER" + "_Randomized");
                    break;
                case 2:
                    _objver2 = ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Type" + _objver1 + "_OBJVER" + "_Randomized");
                    break;
            }
            if (!is_undefined(_objver2))
            {
                var _len = string_length(_objver2);
                var _val1 = string_copy(_objver2, 1, _len - 2);
                var _val2 = ds_map_find_value(g.dm_go_prop, _val1 + "_Object" + "_Idx");
                if (!is_undefined(_val2))
                {
                    _obj = _val2;
                    _ver = str_hex(string_copy(_objver2, _len - 1, 2));
                    _obj_name = object_get_name(_obj);
                    _objver1 = _obj_name + hex_str(_ver);
                }
            }
        }
        var _w = val(ds_map_find_value(dm_go_prop, _obj_name + "_Width"), 16);
        var _h = val(ds_map_find_value(dm_go_prop, _obj_name + "_Height"), 16);
        var _spawn_xl = val(ds_map_find_value(dm_spawn, _spawn_datakey2 + "_x"));
        var _spawn_yt = val(ds_map_find_value(dm_spawn, _spawn_datakey2 + "_y"));
        var _respawn_type = val(ds_map_find_value(dm_go_prop, _objver1 + "_Respawn"));
        _spawn_permission1 = val(ds_map_find_value(dm_spawn, _spawn_datakey1 + "_Spawn_Permission"));
        if (_respawn_type == 3 && _spawn_permission1 != -1)
        {
            ds_map_set(dm_spawn, _spawn_datakey1 + "_Spawn_Permission", 1);
        }
        _spawn_permission = val(ds_map_find_value(dm_spawn, _spawn_datakey1 + "_Spawn_Permission"));
        var _idx1 = ds_grid_width(_dg);
        ds_grid_resize(_dg, _idx1 + 1, ds_grid_height(_dg));
        var _idx = 0;
        ds_grid_set(_dg, _idx1, _idx++, _spawn_datakey1);
        ds_grid_set(_dg, _idx1, _idx++, _obj);
        ds_grid_set(_dg, _idx1, _idx++, _obj_name);
        ds_grid_set(_dg, _idx1, _idx++, _ver);
        ds_grid_set(_dg, _idx1, _idx++, _spawn_xl);
        ds_grid_set(_dg, _idx1, _idx++, _spawn_xl + (_w >> 1));
        ds_grid_set(_dg, _idx1, _idx++, _spawn_yt);
        ds_grid_set(_dg, _idx1, _idx++, _spawn_yt + (_h >> 1));
        ds_grid_set(_dg, _idx1, _idx++, _w);
        ds_grid_set(_dg, _idx1, _idx++, _w >> 1);
        ds_grid_set(_dg, _idx1, _idx++, _h);
        ds_grid_set(_dg, _idx1, _idx++, _h >> 1);
        ds_grid_set(_dg, _idx1, _idx++, _respawn_type);
        ds_grid_set(_dg, _idx1, _idx++, val(ds_map_find_value(f.dm_quests, get_defeated_dk() + _spawn_datakey1)));
        ds_grid_set(_dg, _idx1, _idx++, _spawn_permission);
    }
}
ds_list_destroy(_dl_avail_spawn_dk);
_dl_avail_spawn_dk = undefined;
_dg_encoded = ds_grid_write(_dg);
ds_grid_destroy(_dg);
_dg = undefined;
return _dg_encoded;
