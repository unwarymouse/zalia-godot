var _arg = 0;
var _FILE_NUM = clamp(argument[_arg++], 1, 3);
var _DATAKEY = string(argument[_arg++]);
var _NEW_VALUE = argument[_arg++];
var _WILL_DELETE = 0;
if (argument_count > _arg)
{
    _WILL_DELETE = argument[_arg++];
}
var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
if (file_exists(_FILE_NAME))
{
    var _file_data = ds_map_find_value(global.dm_save_file_data, "_Save_File" + hex_str(_FILE_NUM) + "_Encoded");
    if (is_undefined(_file_data))
    {
        var _file = file_text_open_read(working_directory + _FILE_NAME);
        _file_data = file_text_read_string(_file);
        file_text_close(_file);
    }
    var _dm_save_data = json_decode(_file_data);
    if (_dm_save_data != -1)
    {
        if (_WILL_DELETE)
        {
            ds_map_delete(_dm_save_data, _DATAKEY);
        }
        else
        {
            ds_map_set(_dm_save_data, _DATAKEY, _NEW_VALUE);
        }
        var _dm_save_data_ENCODED = json_encode(_dm_save_data);
        var _file = file_text_open_write(working_directory + _FILE_NAME);
        file_text_write_string(_file, _dm_save_data_ENCODED);
        file_text_close(_file);
        ds_map_set(global.dm_save_file_data, "_Save_File" + hex_str(_FILE_NUM) + "_Encoded", _dm_save_data_ENCODED);
        ds_map_destroy(_dm_save_data);
        _dm_save_data = undefined;
    }
}
