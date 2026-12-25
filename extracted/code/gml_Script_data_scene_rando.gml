var _arg = 0;
var _SCENE_NAME = argument[_arg++];
var _CAN_HAVE_ITEM = 1;
var _CAN_HAVE_CONT_PIECE = 1;
var _CAN_HAVE_PBAG = 1;
var _CAN_HAVE_KEY = 1;
var _CAN_HAVE_1UP = 1;
var _CAN_HAVE_JAR = 1;
var _CAN_HAVE_LOCKED_DOOR = 0;
var _CAN_HAVE_PUSHABLE = 0;
var _CAN_HAVE_KAKUSU = 0;
var _CAN_HAVE_BOSS = 0;
var _CAN_BE_ENCOUNTER = 0;
if (val(ds_map_find_value(g.dm_rm, _SCENE_NAME + "_Enc_Type")) && !_CAN_BE_ENCOUNTER)
{
    exit;
}
for (var _i = 0; _i < 2; _i++)
{
    var _spawn_type;
    if (!_i)
    {
        _spawn_type = "_PRIO";
    }
    else
    {
        _spawn_type = "_PRXM";
    }
    var _spawn_count = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(_SCENE_NAME, _spawn_type, -1)));
    for (var _spawn_idx = 0; _spawn_idx < _spawn_count; _spawn_idx++)
    {
        var _spawn_dk = get_spawn_datakey(_SCENE_NAME, _spawn_type, _spawn_idx);
        var _obj = ds_map_find_value(g.dm_spawn, _spawn_dk + "_obj_idx");
        if (!is_undefined(_obj))
        {
            var _ITEM_TYPE = ds_map_find_value(g.dm_ITEM, object_get_name(_obj) + "_Item" + "_Type");
            if (!is_undefined(_ITEM_TYPE))
            {
                switch (_ITEM_TYPE)
                {
                    case "_HEART":
                        if (_CAN_HAVE_CONT_PIECE)
                        {
                            continue;
                        }
                        else
                        {
                            exit;
                        }
                        break;
                    case "_MAGIC":
                        if (_CAN_HAVE_CONT_PIECE)
                        {
                            continue;
                        }
                        else
                        {
                            exit;
                        }
                        break;
                    case "_KEY":
                        if (_CAN_HAVE_KEY)
                        {
                            continue;
                        }
                        else
                        {
                            exit;
                        }
                        break;
                    case "_PBAG":
                        if (_CAN_HAVE_PBAG)
                        {
                            continue;
                        }
                        else
                        {
                            exit;
                        }
                        break;
                    case "_JAR":
                        if (_CAN_HAVE_JAR)
                        {
                            continue;
                        }
                        else
                        {
                            exit;
                        }
                        break;
                }
            }
            else
            {
                if (is_ancestor(_obj, 198))
                {
                    if (_CAN_HAVE_LOCKED_DOOR)
                    {
                        continue;
                    }
                    else
                    {
                        exit;
                    }
                }
                if (is_ancestor(_obj, 213))
                {
                    if (_CAN_HAVE_PUSHABLE)
                    {
                        continue;
                    }
                    else
                    {
                        exit;
                    }
                }
                if (is_ancestor(_obj, 98))
                {
                    if (_CAN_HAVE_KAKUSU)
                    {
                        continue;
                    }
                    else
                    {
                        exit;
                    }
                }
                if (is_ancestor(_obj, 25))
                {
                    if (_CAN_HAVE_BOSS)
                    {
                        continue;
                    }
                    else
                    {
                        exit;
                    }
                }
            }
        }
    }
}
var _first = 1;
var _EXIT_DIR_COUNT = ds_list_size(g.dl_exit_dirs);
var _group_id_exits = "_Exits:";
for (var _i = 0; _i < _EXIT_DIR_COUNT; _i++)
{
    for (var _j = 0; _j < 16; _j++)
    {
        var _exit_num = ds_list_find_value(g.dl_exit_dirs, _i);
        _exit_num |= _j;
        var _exit_name = _SCENE_NAME + hex_str(_exit_num);
        var _exit_type = ds_map_find_value(g.dm_rm, _exit_name + "_Type");
        if (is_undefined(_exit_type))
        {
            break;
        }
        if (!_first)
        {
            _group_id_exits += "-";
        }
        _group_id_exits += ("_Exit" + hex_str(_exit_num));
        _group_id_exits += ("_Type" + hex_str(_exit_type));
        _group_id_exits += ("_Open" + hex_str(ds_map_find_value(g.dm_rm, _exit_name + "_Open")));
        _first = 0;
    }
}
var _group_id_paths = "_Paths:";
var _dl_conditions = ds_list_create();
_first = 1;
var _datakey0 = _SCENE_NAME + "_Path" + "_Conditions";
var _PATH_COUNT = val(ds_map_find_value(g.dm_rm, _datakey0 + "_Path" + "_Count"));
if (_PATH_COUNT)
{
    for (var _i = 1; _i <= _PATH_COUNT; _i++)
    {
        var _path_condition_id = ds_map_find_value(g.dm_rm, _SCENE_NAME + "_Path" + hex_str(_i) + "_Conditions" + "_ID");
        if (!is_undefined(_path_condition_id))
        {
            var _path_name = string(val(ds_map_find_value(g.dm_rm, _datakey0 + "_Path" + hex_str(_i) + "_Path" + "_Name")));
            if (global.SceneRando_ItemPositioning_METHOD == 2 && string_pos("_Item", _path_name))
            {
                var _item_path_name = string_copy(_path_name, string_pos("_Item", _path_name), string_length("_Item") + 2);
                _data = ds_map_find_value(g.dm_rm, _SCENE_NAME + _item_path_name + "_Conditions" + "_List");
                if (!is_undefined(_data))
                {
                    ds_list_read(_dl_conditions, _data);
                    if (ds_list_size(_dl_conditions) == 1)
                    {
                        ds_map_set(g.dm_rm, _SCENE_NAME + _item_path_name + "_Conditions" + "_Type", ds_list_find_value(_dl_conditions, 0));
                        if (ds_list_find_value(_dl_conditions, 0) == "_None")
                        {
                            continue;
                        }
                    }
                }
            }
            if (!_first)
            {
                _group_id_paths += "-";
            }
            _group_id_paths += _path_condition_id;
            _first = 0;
        }
    }
}
var _brightness = g.RM_BRIGHTNESS_MAX;
var _val = ds_map_find_value(g.dm_rm, g.rm_name + "_DarkRoom");
if (!is_undefined(_val) && _val != -1)
{
    _brightness = 0;
    var _spawn_type = "_PRIO";
    var _spawn_count = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(_SCENE_NAME, _spawn_type, -1)));
    for (var _spawn_idx = 0; _spawn_idx < _spawn_count; _spawn_idx++)
    {
        var _spawn_dk = get_spawn_datakey(_SCENE_NAME, _spawn_type, _spawn_idx);
        var _obj = ds_map_find_value(g.dm_spawn, _spawn_dk + "_obj_idx");
        if (!is_undefined(_obj) && is_ancestor(_obj, 218) && val(ds_map_find_value(g.dm_spawn, _spawn_dk + "_Lit")))
        {
            _brightness = g.RM_BRIGHTNESS_MAX;
            break;
        }
    }
}
var _BRIGHTNESS_ID = "_Brightness" + hex_str(_brightness);
var _GROUP_ID = _group_id_exits + "---" + _group_id_paths;
ds_map_set(global.dm_scene_rando, _SCENE_NAME + "_Group" + "_ID", _GROUP_ID);
ds_map_set(global.dm_scene_rando, "_Scene_Count", val(ds_map_find_value(global.dm_scene_rando, "_Scene_Count")) + 1);
var _SCENE_NUM = val(ds_map_find_value(global.dm_scene_rando, "_Scene_Count"));
ds_map_set(global.dm_scene_rando, _SCENE_NAME + "_Scene" + "_Num", _SCENE_NUM);
ds_map_set(global.dm_scene_rando, "_Scene" + hex_str(_SCENE_NUM) + "_Scene" + "_Name", _SCENE_NAME);
var _dl_group_ids = ds_list_create();
_datakey0 = "_Group_ID_List";
var _data = ds_map_find_value(global.dm_scene_rando, _datakey0);
if (!is_undefined(_data))
{
    ds_list_read(_dl_group_ids, _data);
}
if (ds_list_find_index(_dl_group_ids, _GROUP_ID) == -1)
{
    ds_list_add(_dl_group_ids, _GROUP_ID);
}
ds_map_set(global.dm_scene_rando, _datakey0, ds_list_write(_dl_group_ids));
ds_map_set(global.dm_scene_rando, "_Group_Count", ds_list_size(_dl_group_ids));
var _GROUP_ID_IDX = ds_list_find_index(_dl_group_ids, _GROUP_ID);
ds_map_set(global.dm_scene_rando, _SCENE_NAME + "_Group" + "_ID" + "_Index", _GROUP_ID_IDX);
ds_list_destroy(_dl_group_ids);
_dl_group_ids = undefined;
var _dl_group_scenes = ds_list_create();
_datakey0 = "_Group_ID_Index" + hex_str(_GROUP_ID_IDX) + "_Scene" + "_List";
_data = ds_map_find_value(global.dm_scene_rando, _datakey0);
if (!is_undefined(_data))
{
    ds_list_read(_dl_group_scenes, _data);
}
ds_list_add(_dl_group_scenes, _SCENE_NAME);
ds_map_set(global.dm_scene_rando, _datakey0, ds_list_write(_dl_group_scenes));
ds_list_destroy(_dl_group_scenes);
_dl_group_scenes = undefined;
ds_list_destroy(_dl_conditions);
_dl_conditions = undefined;
