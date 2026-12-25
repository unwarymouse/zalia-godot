var _arg = 0;
FILE_NUM = argument[_arg++];
var _QUEST_NUM = argument[_arg++];
Rando_SEED = argument[_arg++];
var _RANDO_SETTINGS = argument[_arg++];
var _FILE_NAME = ds_list_find_value(f.dl_file_names, FILE_NUM - 1);
var _SAVE_NAME = ds_list_find_value(f.dl_save_names, FILE_NUM - 1);
if (!file_exists(_FILE_NAME))
{
    show_debug_message("");
    show_debug_message("!!! Rando Failed.  File: " + _FILE_NAME + "  does NOT exist." + " !!!");
    show_debug_message("");
    exit;
}
DEBUG = 1;
if (DEBUG)
{
    debug_str = undefined;
    debug_data_count = 0;
    dm_debug_data = ds_map_create();
}
dm_save_data = ds_map_create();
dm_save_data_dungeon_tileset = ds_map_create();
var _dm_SETTINGS = json_decode(_RANDO_SETTINGS);
if (_dm_SETTINGS == -1)
{
    _dm_SETTINGS = ds_map_create();
}
ItemLocations_LIMIT_OBSCURE = val(ds_map_find_value(_dm_SETTINGS, "_LimitObscure"));
ItemLocations_DARKROOM_DIFFICULTY = val(ds_map_find_value(_dm_SETTINGS, "_DarkRoom_Difficulty"));
ItemLocations_NPC_GIVE_HINTS = val(ds_map_find_value(_dm_SETTINGS, "_Item_Location_Hint"));
ItemLocations_ZELDA_HINT = val(ds_map_find_value(_dm_SETTINGS, "_Zelda_Hint"));
ItemLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Item_Locations"));
ItemLocations_INCLUDE_PBAG = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_PBAG_Locations"));
KeyLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Key_Locations"));
SkillLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Skill_Locations"));
SpellLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Spell_Locations"));
SpellCosts_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Spell_Cost"));
Enemy_DIFFICULTY = clamp(val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_Difficulty")), 1, g.RandoEnemy_difficulty_MAX);
EnemyChars_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_Method"));
EnemySpawners_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_Spawner"));
EnemyENIGMA_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_ENIGMA"));
EnemyHP_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_HP"));
EnemyDamage_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Enemy_Damage"));
DungeonRooms_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Dungeon_Room"));
DungeonLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Dungeon_Locations"));
DungeonBoss_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Dungeon_Boss"));
TownLocations_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Town_Locations"));
LevelCosts_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Level_Cost"));
XP_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_XP"));
Scenes_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Scene"));
OverworldBiomes_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Overworld_Biome"));
Palette_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Palette"));
DungeonTileset_WILL_RANDOMIZE = val(ds_map_find_value(_dm_SETTINGS, "_Randomize_Dungeon_Tileset_"));
Attack_LEVEL = val(ds_map_find_value(_dm_SETTINGS, "_File_Start_Level_Attack"), 1);
Magic_LEVEL = val(ds_map_find_value(_dm_SETTINGS, "_File_Start_Level_Magic"), 1);
Life_LEVEL = val(ds_map_find_value(_dm_SETTINGS, "_File_Start_Level_Life"), 1);
ContainersHP_START_COUNT = val(ds_map_find_value(_dm_SETTINGS, "_File_Start_Container_HP"), f.CONT_MIN_HP);
ContainersMP_START_COUNT = val(ds_map_find_value(_dm_SETTINGS, "_File_Start_Container_MP"), f.CONT_MIN_MP);
ds_map_destroy(_dm_SETTINGS);
_dm_SETTINGS = undefined;
Rando_generate(_QUEST_NUM, Rando_SEED);
var _dm_save_data = ds_map_create();
var _RANDO_DATA_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, FILE_NUM - 1) + "_Rando" + "_Data" + ".txt";
if (file_exists(_RANDO_DATA_FILE_NAME))
{
    _file = file_text_open_read(working_directory + _RANDO_DATA_FILE_NAME);
    var _file_data = file_text_read_string(_file);
    file_text_close(_file);
    var _dm_rando_full = json_decode(_file_data);
    if (_dm_rando_full != -1)
    {
        ds_map_copy(_dm_save_data, _dm_rando_full);
        ds_map_destroy(_dm_rando_full);
        _dm_rando_full = undefined;
    }
}
var _datakey = "_Quest" + hex_str(_QUEST_NUM);
ds_map_set(_dm_save_data, _datakey + "_Rando" + "_Data", json_encode(dm_save_data));
ds_map_set(_dm_save_data, _datakey + "_Rando" + "_Debug" + "_Data", json_encode(dm_debug_data));
var _file = file_text_open_write(working_directory + _RANDO_DATA_FILE_NAME);
file_text_write_string(_file, json_encode(_dm_save_data));
file_text_close(_file);
var _DUNGEON_TILESET_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, FILE_NUM - 1) + "_RandoDungeonTilesetData" + ".txt";
_file = file_text_open_write(working_directory + _DUNGEON_TILESET_FILE_NAME);
file_text_write_string(_file, json_encode(dm_save_data_dungeon_tileset));
file_text_close(_file);
var _RANDO_SPOILER_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, FILE_NUM - 1) + "_Rando" + "_Spoiler" + ".txt";
_file = file_text_open_write(working_directory + _RANDO_SPOILER_FILE_NAME);
for (var _i = 0; _i < debug_data_count; _i++)
{
    var _val = ds_map_find_value(dm_debug_data, "_Data01" + hex_str(_i + 1));
    if (!is_undefined(_val) && _val != "" && _val != " ")
    {
        file_text_write_string(_file, _val);
        file_text_writeln(_file);
    }
}
file_text_close(_file);
show_debug_message("");
show_debug_message("Save File  '" + _FILE_NAME + "', Save Name  '" + _SAVE_NAME + "',  rando data saved!");
show_debug_message("");
ds_map_destroy(_dm_save_data);
_dm_save_data = undefined;
ds_map_destroy(dm_save_data);
dm_save_data = undefined;
ds_map_destroy(dm_save_data_dungeon_tileset);
dm_save_data_dungeon_tileset = undefined;
if (DEBUG)
{
    ds_map_destroy(dm_debug_data);
    dm_debug_data = undefined;
}
