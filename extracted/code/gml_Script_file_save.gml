var _arg = 0;
var _FILE_NUM = argument[_arg++];
var _WILL_ELIMINATE = argument[_arg++];
var _dm_save_data = ds_map_create();
var _SAVE_IS_CREATED_STATE = !_WILL_ELIMINATE;
var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
var _SAVE_NAME = ds_list_find_value(f.dl_save_names, _FILE_NUM - 1);
if (_WILL_ELIMINATE)
{
    _SAVE_NAME = string_repeat(" ", 8);
}
if (_WILL_ELIMINATE || !file_exists(_FILE_NAME))
{
    ds_map_clear(_dm_save_data);
    ds_map_set(_dm_save_data, f.SDNAME_save_name, string_repeat(" ", 8));
    var _data = json_encode(_dm_save_data);
    var _file = file_text_open_write(working_directory + _FILE_NAME);
    file_text_write_string(_file, _data);
    file_text_close(_file);
    show_debug_message("");
    show_debug_message(_FILE_NAME + " cleared!");
    show_debug_message("");
    var _DUNGEON_TILESET_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_RandoDungeonTilesetData" + ".txt";
    _data = "";
    _file = file_text_open_write(working_directory + _DUNGEON_TILESET_FILE_NAME);
    file_text_write_string(_file, _data);
    file_text_close(_file);
    show_debug_message("");
    show_debug_message(_DUNGEON_TILESET_FILE_NAME + " cleared!");
    show_debug_message("");
    ds_map_clear(g.dm_RandoHintsRecorder);
    var _RANDO_DATA_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Data" + ".txt";
    _data = "";
    _file = file_text_open_write(working_directory + _RANDO_DATA_FILE_NAME);
    file_text_write_string(_file, _data);
    file_text_close(_file);
    show_debug_message("");
    show_debug_message(_RANDO_DATA_FILE_NAME + " cleared!");
    show_debug_message("");
    var _RANDO_SPOILER_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Spoiler" + ".txt";
    _data = "";
    _file = file_text_open_write(working_directory + _RANDO_SPOILER_FILE_NAME);
    file_text_write_string(_file, _data);
    file_text_close(_file);
    show_debug_message("");
    show_debug_message(_RANDO_SPOILER_FILE_NAME + " cleared!");
    show_debug_message("");
}
if (!_WILL_ELIMINATE)
{
    var _file = file_text_open_read(working_directory + _FILE_NAME);
    var _data = file_text_read_string(_file);
    file_text_close(_file);
    var _dm = json_decode(_data);
    if (_dm != -1)
    {
        ds_map_copy(_dm_save_data, _dm);
        ds_map_destroy(_dm);
        _dm = undefined;
    }
}
ds_map_set(_dm_save_data, "_DateTimeOfSave", date_current_datetime());
ds_map_set(_dm_save_data, "_Quest" + hex_str(f.quest_num) + "_Duration", global.QuestTimer_time);
ds_map_set(_dm_save_data, f.SDNAME_saveCreated, _SAVE_IS_CREATED_STATE);
ds_map_set(_dm_save_data, f.SDNAME_save_name, _SAVE_NAME);
ds_map_set(_dm_save_data, f.SDNAME_questNum, f.quest_num);
ds_map_set(_dm_save_data, "_Game_Complete_Count", f.game_completed_count);
ds_map_set(_dm_save_data, f.SDNAME_deathCount, f.death_count);
ds_map_set(_dm_save_data, f.SDNAME_level_atk, f.level_atk);
ds_map_set(_dm_save_data, f.SDNAME_level_mag, f.level_mag);
ds_map_set(_dm_save_data, f.SDNAME_level_lif, f.level_lif);
ds_map_set(_dm_save_data, f.SDNAME_cont_pieces_hp, f.cont_pieces_hp);
ds_map_set(_dm_save_data, f.SDNAME_cont_pieces_mp, f.cont_pieces_mp);
ds_map_set(_dm_save_data, f.SDNAME_spells, f.spells);
ds_map_set(_dm_save_data, f.SDNAME_items, f.items);
ds_map_set(_dm_save_data, f.SDNAME_skills, f.skills);
ds_map_set(_dm_save_data, "_Skill_Cucco", f.Cucco_skills);
ds_map_set(_dm_save_data, "_Cucco_Spell02_Acquired", g.CuccoSpell2_Acquired);
ds_map_set(_dm_save_data, f.SDNAME_crystals, f.crystals);
ds_map_set(_dm_save_data, f.SDNAME_kakusu, json_encode(f.dm_kakusu));
ds_map_set(_dm_save_data, f.SDNAME_takenKeys, json_encode(f.dm_keys));
ds_map_set(_dm_save_data, f.SDNAME_openedLocks, json_encode(f.dm_openedLocks));
ds_map_set(_dm_save_data, "_PBAG", json_encode(f.dm_PBags));
ds_map_set(_dm_save_data, f.SDNAME_linkDolls, json_encode(f.dm_1up_doll));
ds_map_set(_dm_save_data, f.SDNAME_quests, json_encode(f.dm_quests));
ds_map_set(_dm_save_data, f.SDNAME_exploredRooms, json_encode(f.dm_explored));
if (file_exists(_FILE_NAME))
{
    var _SAVE_DATA = json_encode(_dm_save_data);
    var _file = file_text_open_write(working_directory + _FILE_NAME);
    file_text_write_string(_file, _SAVE_DATA);
    file_text_close(_file);
    ds_map_set(global.dm_save_file_data, "_Save_File" + hex_str(_FILE_NUM) + "_Encoded", _SAVE_DATA);
    ds_map_copy(global.dm_save_file, _dm_save_data);
    show_debug_message("");
    show_debug_message("Save File  '" + _FILE_NAME + "', Save Name  '" + _SAVE_NAME + "',   saved!");
    show_debug_message("");
}
if (!_WILL_ELIMINATE && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
{
    if (ds_map_size(g.dm_RandoHintsRecorder))
    {
        var _RANDO_DATA_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Data" + ".txt";
        if (file_exists(_RANDO_DATA_FILE_NAME))
        {
            var _file = file_text_open_read(working_directory + _RANDO_DATA_FILE_NAME);
            _file_data = file_text_read_string(_file);
            file_text_close(_file);
            var _dm_rando_full = json_decode(_file_data);
            if (_dm_rando_full != -1)
            {
                ds_map_copy(f.dm_rando_full, _dm_rando_full);
                ds_map_set(f.dm_rando_full, "_Found_Hint", json_encode(g.dm_RandoHintsRecorder));
                _file = file_text_open_write(working_directory + _RANDO_DATA_FILE_NAME);
                file_text_write_string(_file, json_encode(f.dm_rando_full));
                file_text_close(_file);
                ds_map_destroy(_dm_rando_full);
                _dm_rando_full = undefined;
            }
        }
    }
    var _RANDO_SPOILER_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Spoiler" + ".txt";
    if (file_exists(_RANDO_SPOILER_FILE_NAME))
    {
        var _POS_KEY1 = "#(";
        var _POS_KEY2 = ")#";
        var _STR_ACQUIRED = "*ACQUIRED*";
        var _dl_text_lines = ds_list_create();
        var _file = file_text_open_read(working_directory + _RANDO_SPOILER_FILE_NAME);
        while (!file_text_eof(_file))
        {
            var _line = file_text_readln(_file);
            if (string_pos("loc_num", _line) && !string_pos(_STR_ACQUIRED, _line))
            {
                var _pos1 = string_pos(_POS_KEY1, _line) + string_length(_POS_KEY1);
                var _pos2 = string_pos(_POS_KEY2, _line);
                var _item_id = string_copy(_line, _pos1, _pos2 - _pos1);
                if (item_acquired(_item_id))
                {
                    _line = string_insert(_STR_ACQUIRED + " ", _line, 1);
                }
            }
            ds_list_add(_dl_text_lines, _line);
        }
        file_text_close(_file);
        _file = file_text_open_write(working_directory + _RANDO_SPOILER_FILE_NAME);
        var _LINE_COUNT = ds_list_size(_dl_text_lines);
        for (var _i = 0; _i < _LINE_COUNT; _i++)
        {
            file_text_write_string(_file, ds_list_find_value(_dl_text_lines, _i));
        }
        file_text_close(_file);
        ds_list_destroy(_dl_text_lines);
        _dl_text_lines = undefined;
    }
}
ds_map_destroy(_dm_save_data);
_dm_save_data = undefined;
