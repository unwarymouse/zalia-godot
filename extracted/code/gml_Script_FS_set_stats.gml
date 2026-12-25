for (var _i = 0; _i < 3; _i++)
{
    var _file_name = ds_list_find_value(f.dl_file_names, _i);
    if (file_exists(_file_name))
    {
        var _file = file_text_open_read(working_directory + _file_name);
        var _file_data = file_text_read_string(_file);
        file_text_close(_file);
        var _dm_data = json_decode(_file_data);
        if (_dm_data != -1)
        {
            ds_map_set(global.dm_save_file_data, "_Save_File" + hex_str(_i + 1) + "_Encoded", _file_data);
            ds_grid_set(dg_stats, _i, 0, val(ds_map_find_value(_dm_data, f.SDNAME_saveCreated)));
            ds_grid_set(dg_stats, _i, 1, val(ds_map_find_value(_dm_data, f.SDNAME_questNum)));
            ds_grid_set(dg_stats, _i, 2, val(ds_map_find_value(_dm_data, f.SDNAME_deathCount)));
            ds_grid_set(dg_stats, _i, 3, val(ds_map_find_value(_dm_data, f.SDNAME_level_atk)));
            ds_grid_set(dg_stats, _i, 4, val(ds_map_find_value(_dm_data, f.SDNAME_level_mag)));
            ds_grid_set(dg_stats, _i, 5, val(ds_map_find_value(_dm_data, f.SDNAME_level_lif)));
            ds_grid_set(dg_stats, _i, 6, val(ds_map_find_value(_dm_data, f.SDNAME_crystals)));
            ds_map_destroy(_dm_data);
            _dm_data = undefined;
        }
    }
}
