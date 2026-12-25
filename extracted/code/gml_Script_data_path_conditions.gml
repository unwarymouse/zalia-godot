var _arg = 0;
var _ORIGIN_EXIT = argument[_arg++];
var _DESTINATION = argument[_arg++];
var _SCENE_NAME = string_copy(_ORIGIN_EXIT, 1, string_length("_WestA_") + 2);
var _path_name_origin = "_Exit" + string_copy(_ORIGIN_EXIT, string_length(_ORIGIN_EXIT) - 1, 2);
var _path_name_destin = _DESTINATION;
if (string_pos("PRIO", _DESTINATION) || string_pos("PRXM", _DESTINATION))
{
    var _SCENE_ITEM_NUM = val(ds_map_find_value(g.dm_spawn, _DESTINATION + _SCENE_NAME + "_Item" + "_Num"));
    _path_name_destin = "_Item" + hex_str(_SCENE_ITEM_NUM);
}
else
{
    _path_name_destin = "_Exit" + string_copy(_DESTINATION, string_length(_DESTINATION) - 1, 2);
}
var _PATH_NAME = _path_name_origin + _path_name_destin;
var _DATAKEY0 = _SCENE_NAME + "_Path" + "_Conditions";
var _DATAKEY1 = _DATAKEY0 + _PATH_NAME;
var _PATH_NUM = val(ds_map_find_value(g.dm_rm, _DATAKEY0 + "_Path" + "_Count")) + 1;
var _DATAKEY2 = _DATAKEY0 + "_Path" + hex_str(_PATH_NUM);
ds_map_set(g.dm_rm, _DATAKEY0 + "_Path" + "_Count", _PATH_NUM);
ds_map_set(g.dm_rm, _DATAKEY1 + "_Path" + "_Num", _PATH_NUM);
ds_map_set(g.dm_rm, _DATAKEY2 + "_Path" + "_Name", _PATH_NAME);
ds_map_set(g.dm_rm, _DATAKEY2 + "_Origin" + "_Exit", _ORIGIN_EXIT);
ds_map_set(g.dm_rm, _DATAKEY2 + "_Destination", _DESTINATION);
ds_map_set(g.dm_rm, _ORIGIN_EXIT + "_Path" + "_Count", val(ds_map_find_value(g.dm_rm, _ORIGIN_EXIT + "_Path" + "_Count")) + 1);
if (string_pos("_Exit", _path_name_destin))
{
    ds_map_set(g.dm_rm, _ORIGIN_EXIT + "_Exit" + "_Path" + "_Count", val(ds_map_find_value(g.dm_rm, _ORIGIN_EXIT + "_Exit" + "_Path" + "_Count")) + 1);
}
var _path_condition_id = "_Path:" + _PATH_NAME + "(";
var _conditions = "";
var _condition_num = 0;
for (var _i = _arg; _i < argument_count; _i++)
{
    if (_condition_num)
    {
        _conditions += "_&&_";
    }
    ds_map_set(g.dm_rm, _DATAKEY1 + "_Condition" + "_Count", ++_condition_num);
    ds_map_set(g.dm_rm, _DATAKEY1 + "_Condition" + hex_str(_condition_num), argument[_i]);
    _conditions += argument[_i];
}
_path_condition_id += (_conditions + ")");
if (string_pos("_Item", _path_name_destin))
{
    var _datakey = _SCENE_NAME + _path_name_destin + "_Conditions" + "_Total";
    ds_map_set(g.dm_rm, _datakey, val(ds_map_find_value(g.dm_rm, _datakey)) + _condition_num);
    var _dl_conditions = ds_list_create();
    _datakey = _SCENE_NAME + _path_name_destin + "_Conditions" + "_List";
    var _DATA = ds_map_find_value(g.dm_rm, _datakey);
    if (!is_undefined(_DATA))
    {
        ds_list_read(_dl_conditions, _DATA);
    }
    var _val;
    if (string_length(_conditions))
    {
        _val = _conditions;
    }
    else
    {
        _val = "_None";
    }
    if (ds_list_find_index(_dl_conditions, _val) == -1)
    {
        ds_list_add(_dl_conditions, _val);
    }
    ds_map_set(g.dm_rm, _datakey, ds_list_write(_dl_conditions));
    ds_list_destroy(_dl_conditions);
    _dl_conditions = undefined;
}
ds_map_set(g.dm_rm, _SCENE_NAME + "_Path" + _PATH_NAME + "_Conditions" + "_ID", _path_condition_id);
ds_map_set(g.dm_rm, _SCENE_NAME + "_Path" + hex_str(_PATH_NUM) + "_Conditions" + "_ID", _path_condition_id);
if (string_pos("_Item", _path_name_destin))
{
    var _datakey = _DESTINATION + "_Path" + "_Conditions" + "_ID";
    ds_map_set(g.dm_spawn, _datakey, val(ds_map_find_value(g.dm_spawn, _datakey), "") + "-" + _path_condition_id);
}
