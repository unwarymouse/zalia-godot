var _FILE_NUM = clamp(argument0, 1, 3);
var _FILE_NAME = ds_list_find_value(f.dl_file_names, _FILE_NUM - 1);
if (!file_exists(_FILE_NAME))
{
    show_debug_message("");
    show_debug_message("file_load(). !!!! WARNING! CANNOT LOAD FILE " + string(_FILE_NUM) + "  '" + _FILE_NAME + "'.  FILE DOES NOT EXIST !!!!");
    show_debug_message("");
    exit;
}
var _file = file_text_open_read(working_directory + _FILE_NAME);
var _file_data = file_text_read_string(_file);
file_text_close(_file);
var _dm_file_data = json_decode(_file_data);
if (_dm_file_data == -1)
{
    show_debug_message("");
    show_debug_message("file_load(). !!!! WARNING! file_load(). `_dm_file_data` failed to get data from '" + _FILE_NAME + "' !!!!");
    show_debug_message("");
    exit;
}
ds_map_clear(g.dm_room_history);
f.quest_num = clamp(val(ds_map_find_value(_dm_file_data, f.SDNAME_questNum)), 1, 2);
global.QuestTimer_time = val(ds_map_find_value(_dm_file_data, "_Quest" + hex_str(f.quest_num) + "_Duration"));
global.QuestTimer_state = 1;
f.game_completed_count = val(ds_map_find_value(_dm_file_data, "_Game_Complete_Count"));
f.death_count = val(ds_map_find_value(_dm_file_data, f.SDNAME_deathCount));
f.level_atk = clamp(val(ds_map_find_value(_dm_file_data, f.SDNAME_level_atk)), 1, 9);
f.level_mag = clamp(val(ds_map_find_value(_dm_file_data, f.SDNAME_level_mag)), 1, 9);
f.level_lif = clamp(val(ds_map_find_value(_dm_file_data, f.SDNAME_level_lif)), 1, 9);
f.cont_pieces_hp = val(ds_map_find_value(_dm_file_data, f.SDNAME_cont_pieces_hp), f.CONT_PIECES_HP_DEF);
f.cont_pieces_mp = val(ds_map_find_value(_dm_file_data, f.SDNAME_cont_pieces_mp), f.CONT_PIECES_MP_DEF);
f.spells = val(ds_map_find_value(_dm_file_data, f.SDNAME_spells));
f.items = val(ds_map_find_value(_dm_file_data, f.SDNAME_items));
f.skills = val(ds_map_find_value(_dm_file_data, f.SDNAME_skills));
f.Cucco_skills = val(ds_map_find_value(_dm_file_data, "_Skill_Cucco"));
g.CuccoSpell2_Acquired = val(ds_map_find_value(_dm_file_data, "_Cucco_Spell02_Acquired"));
f.crystals = val(ds_map_find_value(_dm_file_data, f.SDNAME_crystals));
var _kakusu = val(ds_map_find_value(_dm_file_data, f.SDNAME_kakusu));
var _taken_keys = val(ds_map_find_value(_dm_file_data, f.SDNAME_takenKeys));
var _opened_locks = val(ds_map_find_value(_dm_file_data, f.SDNAME_openedLocks));
var _1up_dolls = val(ds_map_find_value(_dm_file_data, f.SDNAME_linkDolls));
var _taken_pbags = val(ds_map_find_value(_dm_file_data, f.SDNAME_takenPBags));
var _pbags = val(ds_map_find_value(_dm_file_data, "_PBAG"));
var _quests = val(ds_map_find_value(_dm_file_data, f.SDNAME_quests));
var _explored_rooms = val(ds_map_find_value(_dm_file_data, f.SDNAME_exploredRooms));
if (g.mod_ContinueFrom & g.mod_ContinueFrom_TWN2)
{
    f.cont_run_town_num = val(ds_map_find_value(_dm_file_data, "_Save_Town_Num"));
}
f.xp = val(ds_map_find_value(_dm_file_data, "_XP"));
ds_map_clear(f.dm_1up_doll);
f.dm_1up_doll = json_decode(_1up_dolls);
ds_map_clear(f.dm_kakusu);
f.dm_kakusu = json_decode(_kakusu);
ds_map_clear(f.dm_keys);
f.dm_keys = json_decode(_taken_keys);
ds_map_clear(f.dm_openedLocks);
f.dm_openedLocks = json_decode(_opened_locks);
ds_map_clear(f.dm_PBags);
f.dm_PBags = json_decode(_pbags);
ds_map_clear(f.dm_explored);
f.dm_explored = json_decode(_explored_rooms);
ds_map_clear(f.dm_quests);
f.dm_quests = json_decode(_quests);
ds_map_copy(global.dm_save_file, _dm_file_data);
ds_map_clear(global.dm_save_file_settings);
var _dm_save_file_settings_ENCODED = ds_map_find_value(global.dm_save_file, "_Save_File_Settings");
if (!is_undefined(_dm_save_file_settings_ENCODED))
{
    var _dm_save_file_settings = json_decode(_dm_save_file_settings_ENCODED);
    if (_dm_save_file_settings != -1)
    {
        ds_map_copy(global.dm_save_file_settings, _dm_save_file_settings);
        ds_map_destroy(_dm_save_file_settings);
        _dm_save_file_settings = undefined;
    }
}
var _QUEST_KEY = "_Quest" + hex_str(f.quest_num);
ds_map_clear(f.dm_rando_full);
ds_map_clear(f.dm_rando);
ds_map_clear(f.dm_rando_dungeon_tileset);
var _DUNGEON_TILESET_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_RandoDungeonTilesetData" + ".txt";
if (file_exists(_DUNGEON_TILESET_FILE_NAME))
{
    _file = file_text_open_read(working_directory + _DUNGEON_TILESET_FILE_NAME);
    _file_data = file_text_read_string(_file);
    file_text_close(_file);
    var _dm_rando_dungeon_tileset = json_decode(_file_data);
    if (_dm_rando_dungeon_tileset != -1)
    {
        ds_map_copy(f.dm_rando_dungeon_tileset, _dm_rando_dungeon_tileset);
        ds_map_destroy(_dm_rando_dungeon_tileset);
        _dm_rando_dungeon_tileset = undefined;
    }
}
var _val = ds_map_find_value(f.dm_rando_dungeon_tileset, "_Randomized_Tiles01");
if (!is_undefined(_val))
{
    ds_map_read(global.dm_randomized_tiles01, _val);
}
var _RANDO_DATA_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Data" + ".txt";
if (file_exists(_RANDO_DATA_FILE_NAME))
{
    _file = file_text_open_read(working_directory + _RANDO_DATA_FILE_NAME);
    _file_data = file_text_read_string(_file);
    file_text_close(_file);
    var _dm_rando_full = json_decode(_file_data);
    if (_dm_rando_full != -1)
    {
        ds_map_copy(f.dm_rando_full, _dm_rando_full);
        ds_map_destroy(_dm_rando_full);
        _dm_rando_full = undefined;
        var _dm_rando_ENCODED = ds_map_find_value(f.dm_rando_full, _QUEST_KEY + "_Rando" + "_Data");
        if (!is_undefined(_dm_rando_ENCODED))
        {
            var _dm_rando = json_decode(_dm_rando_ENCODED);
            if (_dm_rando != -1)
            {
                ds_map_copy(f.dm_rando, _dm_rando);
                ds_map_destroy(_dm_rando);
                _dm_rando = undefined;
            }
        }
    }
}
ds_map_clear(g.dm_RandoHintsRecorder);
var _dm_hints_ENCODED = ds_map_find_value(f.dm_rando_full, "_Found_Hint");
if (!is_undefined(_dm_hints_ENCODED))
{
    var _dm_hints = json_decode(_dm_hints_ENCODED);
    if (_dm_hints != -1)
    {
        ds_map_copy(g.dm_RandoHintsRecorder, _dm_hints);
        ds_map_destroy(_dm_hints);
        _dm_hints = undefined;
    }
}
_val = ds_map_find_value(f.dm_rando, "_Overworld_TSRC_Randomized");
if (!is_undefined(_val))
{
    ds_map_clear(global.OVERWORLD.dm_Rando_TSRC);
    global.OVERWORLD.dm_Rando_TSRC = json_decode(_val);
}
var _datakey = "_Enemy_HP";
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize" + _datakey)))
{
    var _i = ds_list_size(g.dl_HP) - 1;
    while (_i >= 0)
    {
        ds_list_set(g.dl_HP, _i, val(ds_map_find_value(f.dm_rando, _datakey + hex_str(_i))));
        _i--;
    }
}
_datakey = "_Enemy_Damage";
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize" + _datakey)))
{
    var _EnemyDamage_level_COUNT = ds_grid_height(g.dg_enemy_damage);
    var _i = ds_grid_width(g.dg_enemy_damage) - 1;
    while (_i >= 0)
    {
        var _j = _EnemyDamage_level_COUNT - 1;
        while (_j >= 0)
        {
            ds_grid_set(g.dg_enemy_damage, _i, _j, val(ds_map_find_value(f.dm_rando, _datakey + hex_str(_i) + hex_str(_j)), ds_grid_get(g.dg_enemy_damage, _i, _j)));
            _j--;
        }
        _i--;
    }
}
_datakey = "_Level_Cost";
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize" + _datakey)))
{
    var _count1 = ds_grid_width(f.dg_xp_next);
    var _count2 = ds_grid_height(f.dg_xp_next);
    for (var _i = 0; _i < _count1; _i++)
    {
        for (var _j = 0; _j < _count2; _j++)
        {
            var _datakey1 = _datakey + hex_str(_i) + hex_str(_j);
            ds_grid_set(f.dg_xp_next, _i, _j, val(ds_map_find_value(f.dm_rando, _datakey1), ds_grid_get(f.dg_xp_next, _i, _j)));
        }
    }
}
_datakey = "_XP";
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize" + _datakey)))
{
    var _i = ds_list_size(g.dl_XP) - 1;
    while (_i >= 0)
    {
        ds_list_set(g.dl_XP, _i, val(ds_map_find_value(f.dm_rando, _datakey + hex_str(_i))));
        _i--;
    }
}
_datakey = "_Spell_Cost";
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize" + _datakey)))
{
    var _count1 = ds_grid_width(g.dg_spell_cost);
    var _count2 = ds_grid_height(g.dg_spell_cost);
    for (var _i = 0; _i < _count1; _i++)
    {
        var _spell = sign(_i) << max(_i - 1, 0);
        for (var _j = 0; _j < _count2; _j++)
        {
            _val = val(ds_map_find_value(f.dm_rando, _datakey + hex_str(_i) + hex_str(_j)));
            if (_val)
            {
                var _val1 = val(ds_map_find_value(g.dm_Spell, hex_str(_spell) + "_Rando" + "_Cost" + "_Max"), _val);
                _val = min(_val, _val1);
                ds_grid_set(g.dg_spell_cost, _i, _j, _val);
            }
        }
    }
}
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Locations")))
{
    var _i = 0;
    while (!is_undefined(ds_map_find_value(g.dm_town, "_Town_Name" + hex_str(++_i))))
    {
        var _town_name = ds_map_find_value(g.dm_town, "_Town_Name" + hex_str(_i));
        var _spawn_datakey = ds_map_find_value(g.dm_spawn, "_Wise_Man_Spawn_Datakey" + _town_name);
        if (!is_undefined(_spawn_datakey))
        {
            _spell_name = val(ds_map_find_value(f.dm_rando, _town_name + "_Spell"), "undefined");
            _val = val(ds_map_find_value(g.dm_Spell, "_Bit" + _spell_name));
            if (_val)
            {
                ds_map_set(g.dm_spawn, "_Spell_Bit" + _spawn_datakey, _val);
                var _str = string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name));
            }
        }
    }
}
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
{
    var _COUNT = val(ds_map_find_value(f.dm_rando, "_Total_Location_Count"));
    for (var _i = 1; _i <= _COUNT; _i++)
    {
        var _datakey1 = "_Location" + hex_str(_i);
        var _spawn_datakey = ds_map_find_value(f.dm_rando, _datakey1 + "_Spawn" + "_Datakey");
        var _item_id = ds_map_find_value(f.dm_rando, _datakey1 + "_Item" + "_ID" + "_Randomized");
        if (!is_undefined(_spawn_datakey) && !is_undefined(_item_id))
        {
            ds_map_set(g.dm_spawn, _spawn_datakey + "_Item" + "_ID" + "_Randomized", _item_id);
            ds_map_set(g.dm_spawn, _item_id + "_Spawn" + "_Datakey" + "_Randomized", _spawn_datakey);
        }
    }
}
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Cost")))
{
    var _count1 = ds_grid_width(g.dg_spell_cost);
    var _count2 = ds_grid_height(g.dg_spell_cost);
    for (var _i = 0; _i < _count1; _i++)
    {
        var _spell = sign(_i) << max(_i - 1, 0);
        for (var _j = 0; _j < _count2; _j++)
        {
            _val = ds_grid_get(g.dg_spell_cost, _i, _j);
            var _val1 = val(ds_map_find_value(g.dm_Spell, hex_str(_spell) + "_Rando" + "_Cost" + "_Max"), _val);
            ds_grid_set(g.dg_spell_cost, _i, _j, min(_val, _val1));
        }
    }
}
var _dk2 = "_Spell_Sequence";
var _dk1 = _dk2 + "_Dialogue" + "_Datakey";
var _count = val(ds_map_find_value(f.dm_quests, _dk2 + "_Dialogue" + "_Count"));
var _WILL_CHANGE_FOR_RANDO = val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) && global.Rando_SpellSequence_SPELL_COUNT < _count;
for (var _i = 0; _i < _count; _i++)
{
    var _dk_dialogue = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _dk1 + hex_str(_i + 1));
    if (!is_undefined(_dk_dialogue))
    {
        var _dk3 = _dk2 + hex_str(_i + 1);
        var _val1 = ds_map_find_value(f.dm_quests, _dk3 + "_Dialogue" + "_Hylian");
        var _val2 = ds_map_find_value(f.dm_quests, _dk3 + "_Dialogue");
        var _val3 = ds_map_find_value(f.dm_quests, _dk3);
        if (!is_undefined(_val1) && !is_undefined(_val2) && !is_undefined(_val3))
        {
            ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + "A", _val1);
            ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + "B", _val2);
            ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk_dialogue + _dk2, _val3);
        }
    }
}
f.file_num = _FILE_NUM;
ds_map_destroy(_dm_file_data);
_dm_file_data = undefined;
show_debug_message("");
show_debug_message("FILE '" + _FILE_NAME + "'  LOADED!");
show_debug_message("");
