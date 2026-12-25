var _arg = 0;
var _RM_NAME = argument[_arg++];
var _QUEST_NUM = 1;
if (argument_count > _arg)
{
    _QUEST_NUM = clamp(argument[_arg++], 1, 2);
}
var _file_name = get_scene_tile_file_name(_RM_NAME, _QUEST_NUM);
if (is_undefined(_file_name))
{
    show_debug_message("!!!! WARNING. rm_get_file_data(). _file_name is undefined because `get_scene_tile_file_name('" + _RM_NAME + "', " + string(_QUEST_NUM) + ")` returned undefined !!!!");
    return undefined;
}
_file_name = "rm_tile_data/" + string_copy(_file_name, 1, 5) + "/" + _file_name + ".json";
if (!file_exists(_file_name))
{
    show_debug_message("!!!! WARNING. rm_get_file_data(). File '" + _file_name + "' does not exist !!!!");
    return undefined;
}
var _data = "";
var _FILE = file_text_open_read(_file_name);
while (!file_text_eof(_FILE))
{
    _data += file_text_readln(_FILE);
}
file_text_close(_FILE);
return _data;
