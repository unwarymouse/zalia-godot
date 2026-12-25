BackgroundTileAnimations_VER = 1;
if (!BackgroundTileAnimations_VER)
{
    exit;
}
var _dl1 = ds_list_create();
var _dl2 = ds_list_create();
dm_TILE_ANIM = ds_map_create();
dl_scene_anims = ds_list_create();
var _num = 0;
var _ts = 49;
var _ts_name = background_get_name(_ts);
ds_map_set(dm_TILE_ANIM, "_Anim_Count", ++_num);
ds_map_set(dm_TILE_ANIM, "_Anim" + hex_str(_num) + "_Tileset_" + "_Name", _ts_name);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Tileset_", _ts);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Anim" + "_Num", _num);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Loop", -1);
ds_list_clear(_dl1);
ds_list_clear(_dl2);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 46);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 47);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 48);
var _count = ds_list_size(_dl1);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Frame" + "_Count", _count);
for (var _i = 0; _i < _count; _i++)
{
    var _dk2 = _ts_name + "_Frame";
    var _dk3 = _dk2 + hex_str(_i + 1);
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Tileset_", ds_list_find_value(_dl2, _i));
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Duration", ds_list_find_value(_dl1, _i));
    var _cue = val(ds_map_find_value(dm_TILE_ANIM, _ts_name + "_Duration"));
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Cue", _cue);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Cue" + hex_str(_cue) + "_Frame" + "_Num", _i + 1);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Cue" + hex_str(_cue) + "_Frame" + "_Datakey", _dk3);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Duration", val(ds_map_find_value(dm_TILE_ANIM, _ts_name + "_Duration")) + ds_list_find_value(_dl1, _i));
}
_ts = 50;
_ts_name = background_get_name(_ts);
ds_map_set(dm_TILE_ANIM, "_Anim_Count", ++_num);
ds_map_set(dm_TILE_ANIM, "_Anim" + hex_str(_num) + "_Tileset_" + "_Name", _ts_name);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Tileset_", _ts);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Anim" + "_Num", _num);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Loop", -1);
ds_list_clear(_dl1);
ds_list_clear(_dl2);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 46);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 47);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 48);
ds_list_add(_dl1, 8);
ds_list_add(_dl2, 47);
_count = ds_list_size(_dl1);
ds_map_set(dm_TILE_ANIM, _ts_name + "_Frame" + "_Count", _count);
for (var _i = 0; _i < _count; _i++)
{
    var _dk2 = _ts_name + "_Frame";
    var _dk3 = _dk2 + hex_str(_i + 1);
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Tileset_", ds_list_find_value(_dl2, _i));
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Duration", ds_list_find_value(_dl1, _i));
    var _cue = val(ds_map_find_value(dm_TILE_ANIM, _ts_name + "_Duration"));
    ds_map_set(dm_TILE_ANIM, _dk3 + "_Cue", _cue);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Cue" + hex_str(_cue) + "_Frame" + "_Num", _i + 1);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Cue" + hex_str(_cue) + "_Frame" + "_Datakey", _dk3);
    ds_map_set(dm_TILE_ANIM, _ts_name + "_Duration", val(ds_map_find_value(dm_TILE_ANIM, _ts_name + "_Duration")) + ds_list_find_value(_dl1, _i));
}
ds_list_destroy(_dl1);
_dl1 = undefined;
ds_list_destroy(_dl2);
_dl2 = undefined;
