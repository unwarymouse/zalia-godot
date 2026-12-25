global.SceneRando_enabled = Scenes_WILL_RANDOMIZE;
save_game_pref();
random_set_seed(Rando_SEED);
var _dl_group_scenes1 = ds_list_create();
var _dl_group_scenes2 = ds_list_create();
var _GROUP_COUNT = val(ds_map_find_value(global.dm_scene_rando, "_Group_Count"));
for (var _i = 0; _i < _GROUP_COUNT; _i++)
{
    ds_list_clear(_dl_group_scenes1);
    var _data = ds_map_find_value(global.dm_scene_rando, "_Group_ID_Index" + hex_str(_i) + "_Scene" + "_List");
    if (!is_undefined(_data))
    {
        ds_list_read(_dl_group_scenes1, _data);
        var _count = ds_list_size(_dl_group_scenes1);
        if (_count > 1)
        {
            ds_list_copy(_dl_group_scenes2, _dl_group_scenes1);
            ds_list_shuffle(_dl_group_scenes2);
            for (var _j = 0; _j < _count; _j++)
            {
                var _scene_name1 = ds_list_find_value(_dl_group_scenes1, _j);
                var _scene_name2 = ds_list_find_value(_dl_group_scenes2, _j);
                ds_map_set(dm_save_data, "_SceneRando_Scene_Randomized" + _scene_name1, _scene_name2);
            }
        }
    }
}
ds_list_destroy(_dl_group_scenes1);
_dl_group_scenes1 = undefined;
ds_list_destroy(_dl_group_scenes2);
_dl_group_scenes2 = undefined;
