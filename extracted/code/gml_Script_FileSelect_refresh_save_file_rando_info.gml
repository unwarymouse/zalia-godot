var _FILE_NUM = argument[0];
FileSelect_clear_save_file_rando_info(_FILE_NUM);
var _DATAKEY0 = "_Save_File" + hex_str(_FILE_NUM);
ds_map_set(SaveFileRandoInfo_dm, _DATAKEY0 + "_Surface", 0);
var _file_data = ds_map_find_value(global.dm_save_file_data, _DATAKEY0 + "_Encoded");
if (is_undefined(_file_data))
{
    var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
    if (file_exists(_FILE_NAME))
    {
        var _FILE = file_text_open_read(working_directory + _FILE_NAME);
        _file_data = file_text_read_string(_FILE);
        file_text_close(_FILE);
    }
}
if (!is_undefined(_file_data))
{
    var _dm_FILE = json_decode(_file_data);
    if (_dm_FILE != -1)
    {
        var _dm_save_file_settings_ENCODED = ds_map_find_value(_dm_FILE, "_Save_File_Settings");
        if (!is_undefined(_dm_save_file_settings_ENCODED))
        {
            var _dm_save_file_settings = json_decode(_dm_save_file_settings_ENCODED);
            if (_dm_save_file_settings != -1)
            {
                if (val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_PBAG_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Skill_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Spell_Cost")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Method")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Spawner")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_ENIGMA")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_HP")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Damage")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Room")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Boss")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Town_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Level_Cost")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_XP")))
                {
                    ds_map_set(SaveFileRandoInfo_dm, _DATAKEY0 + "_Rando" + "_Settings", _dm_save_file_settings_ENCODED);
                }
                ds_map_destroy(_dm_save_file_settings);
                _dm_save_file_settings = undefined;
            }
        }
        ds_map_destroy(_dm_FILE);
        _dm_FILE = undefined;
    }
}
ds_map_set(SaveFileRandoInfo_dm, _DATAKEY0 + "_Seed" + "_Quest" + "01", FileSelect_get_file_seed(_FILE_NUM, 1));
ds_map_set(SaveFileRandoInfo_dm, _DATAKEY0 + "_Seed" + "_Quest" + "02", FileSelect_get_file_seed(_FILE_NUM, 2));
