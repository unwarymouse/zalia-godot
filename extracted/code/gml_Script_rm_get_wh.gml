var _QUEST_NUM = 1;
if (argument_count > 2)
{
    _QUEST_NUM = clamp(argument[2], 1, 2);
}
var _DATAKEY = argument[0] + "_FileName" + "_Quest" + hex_str(_QUEST_NUM);
var _file_name = ds_map_find_value(g.dm_rm, _DATAKEY);
if (is_undefined(_file_name))
{
    return 0;
}
_file_name = val(ds_map_find_value(f.dm_rando, _DATAKEY), _file_name);
if (!argument[1])
{
    return val(ds_map_find_value(global.dm_scene_wh, _file_name + "_Width"));
}
return val(ds_map_find_value(global.dm_scene_wh, _file_name + "_Height"));
