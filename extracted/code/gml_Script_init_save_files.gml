var _dm_save_data = ds_map_create();
ds_map_set(_dm_save_data, f.SDNAME_save_name, string_repeat(" ", 8));
var _save_data = json_encode(_dm_save_data);
ds_map_destroy(_dm_save_data);
_dm_save_data = undefined;
for (var _i = 0; _i < 3; _i++)
{
    var _file_num = _i + 1;
    var _file_name = ds_list_find_value(f.dl_file_names, _i);
    if (!file_exists(_file_name))
    {
        var _file = file_text_open_write(working_directory + _file_name);
        file_text_write_string(_file, _save_data);
        file_text_close(_file);
        set_save_props_def();
        file_save(_file_num, 1);
        show_debug_message(_file_name + " created!");
    }
}
