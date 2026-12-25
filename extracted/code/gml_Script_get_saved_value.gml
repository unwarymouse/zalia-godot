var _arg = 0;
var _FILE_NUM = clamp(argument[_arg++], 1, 3);
var _DATAKEY = string(argument[_arg++]);
var _DEFAULT = argument[_arg++];
var _file_data = ds_map_find_value(global.dm_save_file_data, "_Save_File" + hex_str(_FILE_NUM) + "_Encoded");
if (is_undefined(_file_data))
{
    var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
    if (!file_exists(_FILE_NAME))
    {
        return _DEFAULT;
    }
    var _FILE = file_text_open_read(working_directory + _FILE_NAME);
    _file_data = file_text_read_string(_FILE);
    file_text_close(_FILE);
}
var _dm_FILE_DATA = json_decode(_file_data);
if (_dm_FILE_DATA != -1)
{
    var _RETURN = val(ds_map_find_value(_dm_FILE_DATA, _DATAKEY), _DEFAULT);
    ds_map_destroy(_dm_FILE_DATA);
    _dm_FILE_DATA = undefined;
    return _RETURN;
}
return _DEFAULT;
