var _FILE_NUM = argument0;
var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
var _SAVE_NAME = ds_list_find_value(f.dl_save_names, _FILE_NUM - 1);
var _dm_save_file_settings_ENCODED = FileSelect_Rando_get_rando_settings();
var _dm_save_file_settings = json_decode(_dm_save_file_settings_ENCODED);
if (_dm_save_file_settings == -1)
{
    _dm_save_file_settings = ds_map_create();
}
ds_map_copy(global.dm_save_file_settings, _dm_save_file_settings);
var _RANDO_ON;
if (val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Palette")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Tileset_")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_PBAG_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Skill_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Spell_Cost")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Method")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Spawner")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_ENIGMA")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_HP")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Enemy_Damage")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Room")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Dungeon_Boss")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Town_Locations")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_Level_Cost")) || val(ds_map_find_value(_dm_save_file_settings, "_Randomize_XP")))
{
    _RANDO_ON = 1;
}
else
{
    _RANDO_ON = 0;
}
var _val = 1;
if (_RANDO_ON)
{
    _val = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_QUEST, 2);
}
else if (string_pos("ZELDA", _SAVE_NAME) && string_count(" ", _SAVE_NAME) == (string_length(_SAVE_NAME) - 5))
{
    _val = 2;
}
var _QUEST_NUM = _val;
init_new_save_file(_FILE_NUM, _QUEST_NUM);
f.cont_run_town_num = 0;
set_saved_value(_FILE_NUM, "_Save_Town_Num", f.cont_run_town_num);
set_saved_value(_FILE_NUM, get_file_seed_dk(_FILE_NUM, 1), FileSelect_get_file_seed(_FILE_NUM, 1));
set_saved_value(_FILE_NUM, get_file_seed_dk(_FILE_NUM, 2), FileSelect_get_file_seed(_FILE_NUM, 2));
var _dm_save_file;
if (file_exists(_FILE_NAME))
{
    _file = file_text_open_read(working_directory + _FILE_NAME);
    var _data_encoded = file_text_read_string(_file);
    file_text_close(_file);
    _dm_save_file = json_decode(_data_encoded);
    if (_dm_save_file == -1)
    {
        _dm_save_file = ds_map_create();
    }
}
else
{
    _dm_save_file = ds_map_create();
}
ds_map_set(_dm_save_file, "_Save_File_Settings", _dm_save_file_settings_ENCODED);
if (_RANDO_ON)
{
    ds_map_set(_dm_save_file, "_CanUseStartWithSelections", 1);
    ds_map_set(_dm_save_file, f.SDNAME_questNum, _QUEST_NUM);
    ds_map_set(_dm_save_file, f.SDNAME_level_atk, ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_ATTACK, 2));
    ds_map_set(_dm_save_file, f.SDNAME_level_mag, ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_MAGIC, 2));
    ds_map_set(_dm_save_file, f.SDNAME_level_lif, ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_LIFE, 2));
    ds_map_set(_dm_save_file, f.SDNAME_items, ds_map_find_value(_dm_save_file, f.SDNAME_items) | val(ds_map_find_value(_dm_save_file_settings, "_File_Start_Items")));
    var _START_CONT_HP = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_HEART, 2);
    _val = "";
    for (var _i = 1; _i <= _START_CONT_HP; _i++)
    {
        for (var _j = 1; _j <= f.CONT_PIECE_PER_HP; _j++)
        {
            _val += (hex_str(_i) + hex_str(_j));
        }
    }
    ds_map_set(_dm_save_file, f.SDNAME_cont_pieces_hp, _val);
    var _START_CONT_MP = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_MAGIC, 2);
    _val = "";
    for (var _i = 1; _i <= _START_CONT_MP; _i++)
    {
        for (var _j = 1; _j <= f.CONT_PIECE_PER_MP; _j++)
        {
            _val += (hex_str(_i) + hex_str(_j));
        }
    }
    ds_map_set(_dm_save_file, f.SDNAME_cont_pieces_mp, _val);
    var _datakey = f.SDNAME_spells;
    var _START_SPELLS = val(ds_map_find_value(_dm_save_file, _datakey));
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_PROTECT, 2))
    {
        _START_SPELLS |= 1;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_JUMP, 2))
    {
        _START_SPELLS |= 2;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_HEAL, 2))
    {
        _START_SPELLS |= 4;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_FAIRY, 2))
    {
        _START_SPELLS |= 8;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_FIRE, 2))
    {
        _START_SPELLS |= 16;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_REFLECT, 2))
    {
        _START_SPELLS |= 32;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_ENIGMA, 2))
    {
        _START_SPELLS |= 64;
    }
    if (ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor_THUNDER, 2))
    {
        _START_SPELLS |= 128;
    }
    ds_map_set(_dm_save_file, _datakey, _START_SPELLS);
    if (ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABDOWN, 2))
    {
        ds_map_set(_dm_save_file, f.SDNAME_skills, val(ds_map_find_value(_dm_save_file, f.SDNAME_skills)) | 1);
    }
    if (ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABUP, 2))
    {
        ds_map_set(_dm_save_file, f.SDNAME_skills, val(ds_map_find_value(_dm_save_file, f.SDNAME_skills)) | 2);
    }
    var _DOLL_COUNT = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_DOLLS, 2);
    _DOLL_COUNT = clamp(_DOLL_COUNT, 0, val(ds_map_find_value(f.dm_1up_doll, "_Count")) - (_QUEST_NUM == 2));
    if (_DOLL_COUNT)
    {
        for (var _i = 1; _i <= _DOLL_COUNT; _i++)
        {
            var _item_id = ds_map_find_value(f.dm_1up_doll, hex_str(_i) + "_Item" + "_ID");
            if (!is_undefined(_item_id))
            {
                ds_map_set(f.dm_1up_doll, _item_id + "_Acquired", 1);
            }
        }
        _val = json_encode(f.dm_1up_doll);
        ds_map_set(_dm_save_file, f.SDNAME_linkDolls, _val);
    }
}
var _file = file_text_open_write(working_directory + _FILE_NAME);
file_text_write_string(_file, json_encode(_dm_save_file));
file_text_close(_file);
with (instance_create(0, 0, Rando))
{
    var _SEED = get_saved_value(_FILE_NUM, "_File_Seed_Quest" + hex_str(_QUEST_NUM), FileSelect_get_file_seed(_FILE_NUM, _QUEST_NUM));
    Rando_randomize_file(_FILE_NUM, _QUEST_NUM, _SEED, _dm_save_file_settings_ENCODED);
    instance_destroy();
}
if (file_exists(_FILE_NAME))
{
    _file = file_text_open_read(working_directory + _FILE_NAME);
    _file_data = file_text_read_string(_file);
    file_text_close(_file);
    ds_map_set(global.dm_save_file_data, "_Save_File" + hex_str(_FILE_NUM) + "_Encoded", _file_data);
    var _dm_file = json_decode(_file_data);
    if (_dm_file != -1)
    {
        ds_map_copy(global.dm_save_file, _dm_file);
        ds_map_destroy(_dm_file);
        _dm_file = undefined;
    }
}
FileSelect_refresh_save_file_rando_info(_FILE_NUM);
ds_map_destroy(_dm_save_file);
_dm_save_file = undefined;
ds_map_destroy(_dm_save_file_settings);
_dm_save_file_settings = undefined;
