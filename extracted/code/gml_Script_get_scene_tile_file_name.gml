var _arg = 0;
var _SCENE_NAME = argument[_arg++];
var _QUEST_NUM = argument[_arg++];
var _DATAKEY = _SCENE_NAME + "_FileName" + "_Quest" + hex_str(_QUEST_NUM);
var _file_name = ds_map_find_value(g.dm_rm, _DATAKEY);
_file_name = val(ds_map_find_value(f.dm_rando, _DATAKEY), _file_name);
return _file_name;
