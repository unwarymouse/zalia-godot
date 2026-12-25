var _arg = 0;
QUEST_NUM = argument[_arg++];
Rando_SEED = argument[_arg++];
dl_list1 = ds_list_create();
dl_list2 = ds_list_create();
dl_list3 = ds_list_create();
dl_list4 = ds_list_create();
dg_1 = ds_grid_create(0, 0);
dm_quest_puzzles = ds_map_create();
dl_location_NUMS = ds_list_create();
dl_qual_locations = ds_list_create();
dl_qual_locations_new = ds_list_create();
dl_qual_locations_dungeon = ds_list_create();
dl_locations_taken = ds_list_create();
dl_locations1 = ds_list_create();
dl_locations_remaining = ds_list_create();
dl_item_locations_remaining = ds_list_create();
dl_item_location_NUMS = ds_list_create();
dl_ITEMS = ds_list_create();
dl_items_placed = ds_list_create();
dl_prog_guar_items = ds_list_create();
dm_pbag = ds_map_create();
dl_PBAGS = ds_list_create();
dl_pbag_location_NUMS = ds_list_create();
dm_KEYS = ds_map_create();
dl_keys_placed = ds_list_create();
dl_key_location_NUMS = ds_list_create();
dm_spells = ds_map_create();
dl_spell_location_NUMS = ds_list_create();
dl_skills_placed = ds_list_create();
dl_spells_placed = ds_list_create();
dl_START_SPELLS = ds_list_create();
dl_spell_sequence_spells = ds_list_create();
var _spell_sequence = undefined;
var _spell_count = 0;
dl_SPELLS = ds_list_create();
ds_list_add(dl_SPELLS, "_PROTECT");
ds_list_add(dl_SPELLS, "_JUMP");
ds_list_add(dl_SPELLS, "_HEAL");
ds_list_add(dl_SPELLS, "_FAIRY");
ds_list_add(dl_SPELLS, "_FIRE");
ds_list_add(dl_SPELLS, "_REFLECT");
ds_list_add(dl_SPELLS, "_ENIGMA");
ds_list_add(dl_SPELLS, "_THUNDER");
if (QUEST_NUM == 2)
{
    ds_list_add(dl_SPELLS, "_SUMMON");
}
dl_TOWN_NAMES = ds_list_create();
ds_list_add(dl_TOWN_NAMES, "_Rauru");
ds_list_add(dl_TOWN_NAMES, "_Ruto");
ds_list_add(dl_TOWN_NAMES, "_Saria");
ds_list_add(dl_TOWN_NAMES, "_Mido");
ds_list_add(dl_TOWN_NAMES, "_Nabooru");
ds_list_add(dl_TOWN_NAMES, "_Darunia");
ds_list_add(dl_TOWN_NAMES, "_New_Kasuto");
ds_list_add(dl_TOWN_NAMES, "_Old_Kasuto");
if (QUEST_NUM == 2)
{
    ds_list_add(dl_TOWN_NAMES, "_Bulblin");
}
dl_SKILLS = ds_list_create();
ds_list_add(dl_SKILLS, "_STABDOWN");
ds_list_add(dl_SKILLS, "_STABUP");
ds_map_set(dm_save_data, "_PROTECT_Location", "_Rauru");
ds_map_set(dm_save_data, "_JUMP_Location", "_Ruto");
ds_map_set(dm_save_data, "_HEAL_Location", "_Saria");
ds_map_set(dm_save_data, "_FAIRY_Location", "_Mido");
ds_map_set(dm_save_data, "_FIRE_Location", "_Nabooru");
ds_map_set(dm_save_data, "_REFLECT_Location", "_Darunia");
ds_map_set(dm_save_data, "_ENIGMA_Location", "_New_Kasuto");
ds_map_set(dm_save_data, "_THUNDER_Location", "_Old_Kasuto");
ds_map_set(dm_save_data, "_SUMMON_Location", "_Bulblin");
ds_map_set(dm_save_data, "_Rauru_Spell", "_PROTECT");
ds_map_set(dm_save_data, "_Ruto_Spell", "_JUMP");
ds_map_set(dm_save_data, "_Saria_Spell", "_HEAL");
ds_map_set(dm_save_data, "_Mido_Spell", "_FAIRY");
ds_map_set(dm_save_data, "_Nabooru_Spell", "_FIRE");
ds_map_set(dm_save_data, "_Darunia_Spell", "_REFLECT");
ds_map_set(dm_save_data, "_New_Kasuto_Spell", "_ENIGMA");
ds_map_set(dm_save_data, "_Old_Kasuto_Spell", "_THUNDER");
ds_map_set(dm_save_data, "_Bulblin_Spell", "_SUMMON");
SafeLocation_LOC_NUM = -1;
dl_SAFE_LOCATION_NUMS = ds_list_create();
FallingKey_item_placed = 0;
FallingKey_LOC_NUM = -1;
FallingKey_LOC_ID = undefined;
FallingKey_RM_NAME = undefined;
FallingKey_ITEM_ID = undefined;
dl_KEYS = ds_list_create();
Location_COUNT = 0;
ItemLocation_COUNT = 0;
PBagLocation_COUNT = 0;
SpellLocation_COUNT = 0;
KeyLocation_COUNT = 0;
INCLUDE_BOTTLE_LOCATION = 0;
ds_map_set(dm_save_data, "_Rando_Seed", Rando_SEED);
if (DEBUG)
{
    repeat (6)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "==========================================================";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    debug_str = "------------------";
    debug_str = debug_str + "  QUEST-" + string(QUEST_NUM) + "  " + debug_str;
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
}
if (DEBUG)
{
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    var _dl_NAMES = ds_list_create();
    ds_list_add(_dl_NAMES, "_CANDLE", "_GLOVE", "_RAFT", "_BOOTS");
    ds_list_add(_dl_NAMES, "_FLUTE", "_CROSS", "_HAMMER", "_BRACELET");
    ds_list_add(_dl_NAMES, "_MIRROR", "_FLOWER", "_BOOK", "_MEAT");
    ds_list_add(_dl_NAMES, "_SHIELD", "_ALLKEY", "_PENDANT", "_SWORD");
    var _SEED1 = Rando_SEED;
    debug_str = "Rando_SEED Quest-1 $" + hex_str(_SEED1) + ".  ";
    for (_i = 7; _i >= 0; _i--)
    {
        debug_str += (ds_list_find_value(_dl_NAMES, (_SEED1 >> (_i << 2)) & 15) + ", ");
    }
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    _SEED1 ^= 4294967295;
    debug_str = "Rando_SEED Quest-2 $" + hex_str(_SEED1) + ".  ";
    for (_i = 7; _i >= 0; _i--)
    {
        debug_str += (ds_list_find_value(_dl_NAMES, (_SEED1 >> (_i << 2)) & 15) + ", ");
    }
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    ds_list_destroy(_dl_NAMES);
    _dl_NAMES = undefined;
}
if (DEBUG)
{
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    debug_str = "QUEST-" + string(QUEST_NUM) + ", ATK-" + string(Attack_LEVEL) + " MAG-" + string(Magic_LEVEL) + " LIF-" + string(Life_LEVEL);
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    if (ItemLocations_WILL_RANDOMIZE)
    {
        debug_str += ("LESS OBSCURE LOCS-" + string(ItemLocations_LIMIT_OBSCURE) + ", ");
        debug_str = "DARKROOM DIFF-" + string(ItemLocations_DARKROOM_DIFFICULTY) + ", ";
        debug_str += "ITEMS, ";
        if (ItemLocations_INCLUDE_PBAG)
        {
            debug_str += "PBAGS, ";
        }
        if (KeyLocations_WILL_RANDOMIZE)
        {
            debug_str += "KEYS, ";
        }
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    if (SpellLocations_WILL_RANDOMIZE || SpellCosts_WILL_RANDOMIZE)
    {
        debug_str = "";
        if (SpellLocations_WILL_RANDOMIZE)
        {
            debug_str += "SPELLS, ";
        }
        if (SpellCosts_WILL_RANDOMIZE)
        {
            debug_str += "SPELL COSTS, ";
        }
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    if (EnemyChars_WILL_RANDOMIZE || EnemySpawners_WILL_RANDOMIZE || EnemyENIGMA_WILL_RANDOMIZE || EnemyHP_WILL_RANDOMIZE || EnemyDamage_WILL_RANDOMIZE)
    {
        debug_str = "";
        switch (EnemyChars_WILL_RANDOMIZE)
        {
            case 1:
                debug_str += "ENEMY SPAWNS, ";
                break;
            case 2:
                debug_str += "ENEMY TYPES, ";
                break;
        }
        if (EnemySpawners_WILL_RANDOMIZE)
        {
            debug_str += "ENEMY SPAWNERS, ";
        }
        if (EnemyENIGMA_WILL_RANDOMIZE)
        {
            debug_str += "ENIGMA ENEMIES, ";
        }
        if (EnemyHP_WILL_RANDOMIZE)
        {
            debug_str += "ENEMY HP, ";
        }
        if (EnemyDamage_WILL_RANDOMIZE)
        {
            debug_str += "ENEMY DAMAGE, ";
        }
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    if (LevelCosts_WILL_RANDOMIZE || XP_WILL_RANDOMIZE || Palette_WILL_RANDOMIZE)
    {
        debug_str = "";
        if (LevelCosts_WILL_RANDOMIZE)
        {
            debug_str += "LEVEL COSTS, ";
        }
        if (XP_WILL_RANDOMIZE)
        {
            debug_str += "XP, ";
        }
        if (Palette_WILL_RANDOMIZE)
        {
            debug_str += "PALETTES, ";
        }
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
}
ds_list_copy(g.dl_XP, g.dl_XP_DEFAULT);
ds_list_copy(g.dl_HP, g.dl_HP_DEFAULT);
ds_map_copy(g.dm_spawn, g.dm_spawn_DEFAULT);
ds_map_copy(f.dm_PBags, f.dm_PBags_DEFAULT);
ds_map_copy(f.dm_1up_doll, f.dm_1up_doll_DEFAULT);
ds_map_copy(f.dm_keys, f.dm_keys_DEFAULT);
ds_grid_copy(f.dg_xp_next, f.dg_xp_next_DEFAULT);
ds_grid_copy(g.dg_spell_cost, g.dg_spell_cost_DEFAULT);
ds_grid_copy(g.dg_enemy_damage, g.dg_enemy_damage_DEFAULT);
if (SpellLocations_WILL_RANDOMIZE || ItemLocations_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    new_quest_init_puzzles(global.Rando_SpellSequence_SPELL_COUNT);
    var _dk2 = "_Spell_Sequence";
    var _SpellSequencePuzzle_COUNT = val(ds_map_find_value(f.dm_quests, _dk2 + "_Dialogue" + "_Count"));
    for (_i = 1; _i <= _SpellSequencePuzzle_COUNT; _i++)
    {
        var _dk3 = "_Spell_Sequence" + hex_str(_i);
        var _val3 = ds_map_find_value(f.dm_quests, _dk3);
        if (!is_undefined(_val3))
        {
            var _count1 = string_length(_val3) >> 1;
            for (var _j = 0; _j < _count1; _j++)
            {
                var _dk4 = string_copy(_val3, (_j << 1) + 1, 2);
                var _spell_name = ds_map_find_value(g.dm_Spell, _dk4 + "_Name");
                if (!is_undefined(_spell_name) && ds_list_find_index(dl_spell_sequence_spells, _spell_name) == -1)
                {
                    ds_list_add(dl_spell_sequence_spells, _spell_name);
                }
            }
        }
    }
    LocCatID_West01 = "_West01";
    LocCatID_West02 = "_West02";
    LocCatID_Nabo01 = "_Nabo01";
    LocCatID_Daru01 = "_Daru01";
    LocCatID_Kasu01 = "_Kasu01";
    LocCatID_DMtn01 = "_DMtn01";
    LocCatID_Maze01 = "_Maze01";
    LocCatID_NIsl01 = "_NIsl01";
    LocCatID_VOD01 = "_VOD01";
    LocCatID_Sari01 = "_Sari01";
    LocCatID_RMtn01 = "_RMtn01";
    LocCatID_SCon01 = "_SCon01";
    LocCatID_DragMr = "_Drag01";
    LocCatID_Dngn01 = "_Dngn01";
    LocCatID_Town01 = "_Town01";
    Rando_init_location_data();
}
Rando_randomize_overworld_biomes();
Rando_randomize_scenes();
Rando_randomize_dungeon_tilesets();
Rando_randomize_palettes();
Rando_randomize_enemies();
if (LevelCosts_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    var _datakey = "_Level_Cost";
    var _count = ds_grid_height(f.dg_xp_next);
    _i = ds_grid_width(f.dg_xp_next) - 1;
    while (_i >= 0)
    {
        var _val0 = -1;
        var _val2 = 1;
        for (var _j = 0; _j < _count; _j++)
        {
            var _val1 = ds_grid_get(f.dg_xp_next, _i, _j);
            if (_val0 == -1)
            {
                _val2 = _val1;
            }
            if (_val0 == -1 || _val1 != _val0)
            {
                _val0 = _val1;
                var _max = _val0 + round(_val0 * 0.25);
                var _min = _val0 - round(_val0 * 0.25);
                var _val = _min + irandom(_max - _min);
                _min = _val2 + 1;
                _max = 9999 - (_count - 1 - _j);
                _val = clamp(_val, _min, _max);
                _val2 = _val;
            }
            ds_map_set(dm_save_data, _datakey + hex_str(_i) + hex_str(_j), _val2);
            if (0 && DEBUG)
            {
                if (!_j)
                {
                    debug_str = "";
                    sdm(debug_str);
                    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                }
                debug_str = _datakey + "_" + hex_str(_i) + hex_str(_j);
                debug_str += (" " + string(_val2) + " $" + hex_str(_val2));
                sdm(debug_str);
                ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
            }
        }
        _i--;
    }
}
if (XP_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    var _datakey = "_XP";
    var _count = ds_list_size(g.dl_XP);
    for (_i = 0; _i < _count; _i++)
    {
        var _val = ds_list_find_value(g.dl_XP, _i);
        if (_val)
        {
            var _val0 = max(round(_val * 0.25), 1);
            var _max = _val + _val0;
            var _min = _val - _val0;
            _val = _min + irandom(_max - _min);
            _val = max(_val, 1);
        }
        ds_map_set(dm_save_data, _datakey + hex_str(_i), _val);
        if (0 && DEBUG)
        {
            debug_str = string(_val);
            debug_str = string_repeat(" ", 4 - string_length(debug_str)) + debug_str;
            debug_str = "dl_XP[|$" + hex_str(_i) + "] = " + debug_str;
            sdm(debug_str);
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        }
    }
}
if (TownLocations_WILL_RANDOMIZE)
{
    Rando_randomize_town_locations();
}
if (DungeonRooms_WILL_RANDOMIZE)
{
}
if (DungeonLocations_WILL_RANDOMIZE)
{
    if (DEBUG)
    {
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
        debug_str = "--- DUNGEON LOCATION RANDO ---";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    random_set_seed(Rando_SEED);
    ds_list_clear(dl_list1);
    ds_list_add(dl_list1, "_PalcA_");
    ds_list_add(dl_list1, "_PalcB_");
    ds_list_add(dl_list1, "_PalcC_");
    ds_list_add(dl_list1, "_PalcD_");
    ds_list_add(dl_list1, "_PalcE_");
    ds_list_add(dl_list1, "_PalcF_");
    ds_list_add(dl_list1, "_PalcG_");
    ds_list_copy(dl_list2, dl_list1);
    ds_list_shuffle(dl_list2);
    var _dl_list1_COUNT = ds_list_size(dl_list1);
    for (_i = 0; _i < _dl_list1_COUNT; _i++)
    {
        var _area1 = ds_list_find_value(dl_list1, _i);
        var _area2 = ds_list_find_value(dl_list2, _i);
        var _dungeon_name1, _datakey;
        switch (_area1)
        {
            default:
                _datakey = "0";
                _dungeon_name1 = "0";
                break;
            case "_PalcA_":
                _datakey = "_OWRC_Parapa_Palace01";
                _dungeon_name1 = "_Parapa_Palace";
                break;
            case "_PalcB_":
                _datakey = "_OWRC_Midoro_Palace01";
                _dungeon_name1 = "_Midoro_Palace";
                break;
            case "_PalcC_":
                _datakey = "_OWRC_Island_Palace01";
                _dungeon_name1 = "_Island_Palace";
                break;
            case "_PalcD_":
                _datakey = "_OWRC_Maze_Island_Palace01";
                _dungeon_name1 = "_Maze_Island_Palace";
                break;
            case "_PalcE_":
                _datakey = "_OWRC_Palace_On_The_Sea01";
                _dungeon_name1 = "_Palace_On_The_Sea";
                break;
            case "_PalcF_":
                _datakey = "_OWRC_Three_Eye_Rock_Palace01";
                _dungeon_name1 = "_Three_Eye_Rock_Palace";
                break;
            case "_PalcG_":
                _datakey = "_OWRC_Great_Palace01";
                _dungeon_name1 = "_Great_Palace";
                break;
            case "_PalcH_":
                _datakey = "_OWRC_Dragmire_Tower01";
                _dungeon_name1 = "_Dragmire_Tower";
                break;
        }
        var _dungeon_num1 = val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _dungeon_name1));
        var _owrc1 = val(ds_map_find_value(global.OVERWORLD.dm, _datakey), -1);
        var _dungeon_name2;
        switch (_area2)
        {
            default:
                _datakey = "0";
                _dungeon_name2 = "0";
                break;
            case "_PalcA_":
                _datakey = "_OWRC_Parapa_Palace01";
                _dungeon_name2 = "_Parapa_Palace";
                break;
            case "_PalcB_":
                _datakey = "_OWRC_Midoro_Palace01";
                _dungeon_name2 = "_Midoro_Palace";
                break;
            case "_PalcC_":
                _datakey = "_OWRC_Island_Palace01";
                _dungeon_name2 = "_Island_Palace";
                break;
            case "_PalcD_":
                _datakey = "_OWRC_Maze_Island_Palace01";
                _dungeon_name2 = "_Maze_Island_Palace";
                break;
            case "_PalcE_":
                _datakey = "_OWRC_Palace_On_The_Sea01";
                _dungeon_name2 = "_Palace_On_The_Sea";
                break;
            case "_PalcF_":
                _datakey = "_OWRC_Three_Eye_Rock_Palace01";
                _dungeon_name2 = "_Three_Eye_Rock_Palace";
                break;
            case "_PalcG_":
                _datakey = "_OWRC_Great_Palace01";
                _dungeon_name2 = "_Great_Palace";
                break;
            case "_PalcH_":
                _datakey = "_OWRC_Dragmire_Tower01";
                _dungeon_name2 = "_Dragmire_Tower";
                break;
        }
        var _dungeon_num2 = val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _dungeon_name2));
        var _owrc2 = val(ds_map_find_value(global.OVERWORLD.dm, _datakey), -1);
        ds_map_set(dm_save_data, "_Dungeon_Rando" + _dungeon_name2 + "A", _dungeon_name1);
        ds_map_set(dm_save_data, "_Dungeon_Rando" + _dungeon_name1 + "B", _dungeon_name2);
        if (_area1 != _area2)
        {
            var _datakey2 = get_dk_dungeon_entrance(_dungeon_num2);
            var _exit_name2 = ds_map_find_value(g.dm_rm, _datakey2);
            for (var _j = 0; _j < 256; _j++)
            {
                var _rm_name2 = _area2 + hex_str(_j);
                if (!is_undefined(ds_map_find_value(g.dm_rm, _rm_name2 + "_Rm" + "_Num" + "_Game")))
                {
                    ds_map_set(dm_save_data, _rm_name2 + "_Dungeon" + "_Name", _dungeon_name1);
                    if (!is_undefined(_exit_name2))
                    {
                        ds_map_set(dm_save_data, _rm_name2 + "_Dungeon" + "_Entrance", _exit_name2);
                    }
                    ds_map_set(dm_save_data, _rm_name2 + "_OWRC", _owrc1);
                }
            }
            for (var _j = 0; _j < 4; _j++)
            {
                var _val = 1 << _j;
                _datakey = hex_str(_val) + "_Exit";
                var _exit_name3 = ds_map_find_value(global.OVERWORLD.dm, hex_str(_owrc1) + _datakey);
                var _exit_name4 = ds_map_find_value(global.OVERWORLD.dm, hex_str(_owrc2) + _datakey);
                if (!is_undefined(_exit_name3) && !is_undefined(_exit_name4))
                {
                    if (_val & 12)
                    {
                        _datakey = hex_str(_val ^ 12) + "_Exit";
                    }
                    ds_map_set(dm_save_data, hex_str(_owrc1) + _datakey, _exit_name4);
                }
            }
            var _DUNGEON2_ENTRANCE_COUNT = val(ds_map_find_value(g.dm_rm, _area2 + "_Entrance" + "_Count"));
            for (var _j = 1; _j <= _DUNGEON2_ENTRANCE_COUNT; _j++)
            {
                _datakey = _area2 + "_Entrance" + hex_str(_j);
                var _exit_name3 = ds_map_find_value(g.dm_rm, _datakey);
                if (is_undefined(_exit_name3))
                {
                    sdm("");
                    sdm("!!! WARNING !!!  g.dm_rm[?" + _datakey + "] is undefined.");
                    sdm("");
                }
                else
                {
                    _datakey = _exit_name3 + "_goto_reen";
                    var _exit_name4 = ds_map_find_value(g.dm_rm, _datakey);
                    if (is_undefined(_exit_name4))
                    {
                        sdm("");
                        sdm("!!! WARNING !!!  g.dm_rm[?" + _datakey + "] is undefined.");
                        sdm("");
                    }
                    else if (!val(ds_map_find_value(g.dm_rm, _exit_name3 + "_Rando" + "_Safe")))
                    {
                        ds_map_set(dm_save_data, _exit_name3 + "_goto_reen", "_OvrwA_" + hex_str(_owrc1));
                        ds_map_set(dm_save_data, _exit_name3 + "_OWRC", _owrc1);
                    }
                }
            }
            if (_dungeon_name1 == "_Great_Palace")
            {
                var _exit_name1 = ds_map_find_value(g.dm_rm, "_Boss_Dungeon_Exit_Name" + _dungeon_name1);
                _exit_name2 = ds_map_find_value(g.dm_rm, "_Boss_Dungeon_Exit_Name" + _dungeon_name2);
                var _exit_name3 = ds_map_find_value(g.dm_rm, string(val(_exit_name1)) + "_goto_reen");
                if (!is_undefined(_exit_name2) && !is_undefined(_exit_name3))
                {
                    ds_map_set(dm_save_data, _exit_name2 + "_goto_reen", _exit_name3);
                    ds_map_set(dm_save_data, _exit_name3 + "_goto_reen", _exit_name2);
                }
            }
        }
        if (DEBUG)
        {
            debug_str = _area1 + " - " + _area2 + " : ";
            debug_str += _dungeon_name1;
            debug_str += string_repeat(" ", string_length("_Three_Eye_Rock_Palace") - string_length(_dungeon_name1));
            debug_str += (" - " + _dungeon_name2);
            sdm(debug_str);
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        }
    }
    if (DEBUG)
    {
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
}
if (DungeonBoss_WILL_RANDOMIZE)
{
    if (DEBUG)
    {
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
        debug_str = "--- BOSS RANDO ---";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    random_set_seed(Rando_SEED);
    var _dl_a_dungeon_name = ds_list_create();
    var _dl_b_dungeon_name = ds_list_create();
    var _dl_c_dungeon_name = ds_list_create();
    ds_list_clear(_dl_b_dungeon_name);
    ds_list_add(_dl_b_dungeon_name, "_Parapa_Palace");
    ds_list_add(_dl_b_dungeon_name, "_Midoro_Palace");
    ds_list_add(_dl_b_dungeon_name, "_Island_Palace");
    ds_list_add(_dl_b_dungeon_name, "_Maze_Island_Palace");
    ds_list_add(_dl_b_dungeon_name, "_Palace_On_The_Sea");
    ds_list_add(_dl_b_dungeon_name, "_Three_Eye_Rock_Palace");
    var _dm_music = ds_map_create();
    var _dm_palette = ds_map_create();
    ds_list_clear(_dl_a_dungeon_name);
    var _dl_b_dungeon_name_COUNT = ds_list_size(_dl_b_dungeon_name);
    for (_i = 0; _i < _dl_b_dungeon_name_COUNT; _i++)
    {
        var _b_dungeon_name = ds_list_find_value(_dl_b_dungeon_name, _i);
        var _datakey = "_Dungeon_Rando" + _b_dungeon_name + "A";
        var _a_dungeon_name = ds_map_find_value(dm_save_data, _datakey);
        if (DungeonLocations_WILL_RANDOMIZE && is_undefined(_a_dungeon_name))
        {
            sdm("");
            sdm("!!! WARNING !!!  dm_save_data[?" + _datakey + "] is undefined.");
            sdm("");
        }
        ds_list_add(_dl_a_dungeon_name, val(_a_dungeon_name, _b_dungeon_name));
    }
    ds_list_copy(_dl_c_dungeon_name, _dl_b_dungeon_name);
    ds_list_shuffle(_dl_c_dungeon_name);
    var _val1 = string_length(ds_list_find_value(_dl_a_dungeon_name, 0));
    var _val2 = _val1;
    var _dl_a_dungeon_name_COUNT = ds_list_size(_dl_a_dungeon_name);
    for (_i = 0; _i < _dl_a_dungeon_name_COUNT; _i++)
    {
        var _val = string_length(ds_list_find_value(_dl_a_dungeon_name, _i));
        _val1 = min(_val1, _val);
        _val2 = max(_val2, _val);
    }
    var _LEN1 = _val1;
    var _LEN2 = _val2;
    for (_i = 0; _i < _dl_a_dungeon_name_COUNT; _i++)
    {
        var _a_dungeon_name = ds_list_find_value(_dl_a_dungeon_name, _i);
        var _a_dungeon_num = val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _a_dungeon_name));
        var _a_dungeon_area = val(ds_map_find_value(g.dm_dungeon, _a_dungeon_name + "_Area"), "undefined");
        var _datakey = "_Boss_Scene_Name" + _a_dungeon_name;
        var _scene_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_scene_name))
        {
            sdm("!!! WARNING !!!  _a_scene_name - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _a_scene_name = _scene_name;
        _datakey = "_Boss_Dungeon_Exit_Name" + _a_dungeon_name;
        var _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _a_exit_name1a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _a_exit_name1a = _exit_name;
        _datakey = _a_exit_name1a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _a_exit_name1b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _a_exit_name1b = _exit_name;
        _datakey = _a_dungeon_name + "_Boss" + "_Scene" + "_Entrance" + "_Exit";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _a_exit_name2a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _a_exit_name2a = _exit_name;
        _datakey = _a_exit_name2a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _a_exit_name2b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _a_exit_name2b = _exit_name;
        var _a_owrc = ds_map_find_value(g.dm_rm, _a_scene_name + "_OWRC");
        _a_owrc = val(ds_map_find_value(dm_save_data, _a_scene_name + "_OWRC"), _a_owrc);
        var _a_map_area_name = val(ds_map_find_value(g.dm_rm, _a_scene_name + "_Map_Area_Name"), "???");
        var _b_dungeon_name = ds_list_find_value(_dl_b_dungeon_name, _i);
        var _b_dungeon_num = val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _b_dungeon_name));
        var _b_dungeon_area = val(ds_map_find_value(g.dm_dungeon, _b_dungeon_name + "_Area"), "undefined");
        _datakey = "_Boss_Scene_Name" + _b_dungeon_name;
        _scene_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_scene_name))
        {
            sdm("!!! WARNING !!!  _b_scene_name - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _b_scene_name = _scene_name;
        _datakey = "_Boss_Dungeon_Exit_Name" + _b_dungeon_name;
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _b_exit_name1a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _b_exit_name1a = _exit_name;
        _datakey = _b_exit_name1a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _b_exit_name1b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _b_exit_name1b = _exit_name;
        _datakey = _b_dungeon_name + "_Boss" + "_Scene" + "_Entrance" + "_Exit";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _b_exit_name2a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _b_exit_name2a = _exit_name;
        _datakey = _b_exit_name2a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _b_exit_name2b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _b_exit_name2b = _exit_name;
        var _b_owrc = ds_map_find_value(g.dm_rm, _b_scene_name + "_OWRC");
        _b_owrc = val(ds_map_find_value(dm_save_data, _b_scene_name + "_OWRC"), _b_owrc);
        var _b_map_area_name = val(ds_map_find_value(g.dm_rm, _b_scene_name + "_Map_Area_Name"), "???");
        var _c_dungeon_name = ds_list_find_value(_dl_c_dungeon_name, _i);
        var _c_dungeon_num = val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num" + _c_dungeon_name));
        var _c_dungeon_area = val(ds_map_find_value(g.dm_dungeon, _c_dungeon_name + "_Area"), "undefined");
        _datakey = "_Boss_Scene_Name" + _c_dungeon_name;
        _scene_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_scene_name))
        {
            sdm("!!! WARNING !!!  _c_scene_name - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _c_scene_name = _scene_name;
        _datakey = "_Boss_Dungeon_Exit_Name" + _c_dungeon_name;
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _c_exit_name1a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _c_exit_name1a = _exit_name;
        _datakey = _c_exit_name1a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _c_exit_name1b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _c_exit_name1b = _exit_name;
        _datakey = _c_dungeon_name + "_Boss" + "_Scene" + "_Entrance" + "_Exit";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _c_exit_name2a - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _c_exit_name2a = _exit_name;
        _datakey = _c_exit_name2a + "_goto_reen";
        _exit_name = ds_map_find_value(g.dm_rm, _datakey);
        if (is_undefined(_exit_name))
        {
            sdm("!!! WARNING !!!  _c_exit_name2b - g.dm_rm[?" + _datakey + "] is undefined.");
        }
        var _c_exit_name2b = _exit_name;
        var _c_owrc = ds_map_find_value(g.dm_rm, _c_scene_name + "_OWRC");
        _c_owrc = val(ds_map_find_value(dm_save_data, _c_scene_name + "_OWRC"), _c_owrc);
        var _c_map_area_name = val(ds_map_find_value(g.dm_rm, _c_scene_name + "_Map_Area_Name"), "???");
        if (_c_scene_name != _b_scene_name)
        {
            ds_map_set(dm_save_data, _b_scene_name + "_Overworld" + "_Dungeon" + "_Name", _a_dungeon_name);
            ds_map_set(dm_save_data, _c_scene_name + "_Overworld" + "_Dungeon" + "_Name", _a_dungeon_name);
            ds_map_set(dm_save_data, "_Boss_Scene_Name" + _b_scene_name + "_Randomized", _c_scene_name);
            ds_map_set(dm_save_data, "_Boss_Scene_Name" + _c_scene_name + "_Normal", _b_scene_name);
            ds_map_set(dm_save_data, "_Dungeon" + hex_str(_c_dungeon_num) + "_Dungeon" + "_Num", _b_dungeon_num);
            ds_map_set(dm_save_data, _c_scene_name + "_Dungeon" + "_Num", _b_dungeon_num);
            ds_map_set(dm_save_data, _c_scene_name + "_Dungeon" + "_Area", _b_dungeon_area);
            ds_map_set(dm_save_data, _c_scene_name + "_Scene" + "_Name", _b_scene_name);
            ds_map_set(dm_save_data, _c_scene_name + "_Map_Area_Name", _b_map_area_name);
            _datakey = get_dk_dungeon_entrance(get_dungeon_num(_b_scene_name));
            _exit_name = ds_map_find_value(g.dm_rm, _datakey);
            if (!is_undefined(_exit_name))
            {
                ds_map_set(dm_save_data, _c_scene_name + "_Dungeon" + "_Entrance", _exit_name);
            }
            else
            {
                sdm("");
                sdm("!!! WARNING !!!  g.dm_rm[?" + _datakey + "] is undefined.");
                sdm("");
            }
            if (string_pos("_OvrwA_", _a_exit_name1b))
            {
                var _owrc1 = string_copy(_a_exit_name1b, string_length("_OvrwA_") + 1, 4);
                _owrc1 = str_hex(_owrc1);
                ds_map_set(dm_save_data, _c_exit_name1a + "_OWRC", _owrc1);
            }
            else
            {
                ds_map_set(dm_save_data, _a_exit_name1b + "_goto_reen", _c_exit_name1a);
            }
            ds_map_set(dm_save_data, _c_exit_name1a + "_goto_reen", _a_exit_name1b);
            ds_map_set(dm_save_data, _c_exit_name2a + "_goto_reen", _b_exit_name2b);
            ds_map_set(dm_save_data, _b_exit_name2b + "_goto_reen", _c_exit_name2a);
            var _dk_music2 = ds_map_find_value(g.dm_rm, _b_scene_name + "_Music");
            if (!is_undefined(_dk_music2))
            {
                ds_map_set(dm_save_data, _c_scene_name + "_Music", _dk_music2);
            }
            var _palette = ds_map_find_value(dm_save_data, "_Palette_Rando" + _b_scene_name);
            if (!is_undefined(_palette))
            {
                ds_map_set(_dm_palette, hex_str(_i) + "_c_scene_name", _c_scene_name);
                ds_map_set(_dm_palette, hex_str(_i) + "_palette", _palette);
            }
            _datakey = _b_scene_name + "_FileName" + "_Quest" + "01";
            var _file_name = ds_map_find_value(g.dm_rm, _datakey);
            if (!is_undefined(_file_name))
            {
                _palette = ds_map_find_value(p.dm_scene_palette, _file_name + "_BGR");
                if (!is_undefined(_palette))
                {
                    ds_map_set(dm_save_data, _c_scene_name + "_Palette", _palette);
                }
            }
            ds_map_set(dm_save_data, _c_scene_name + "_OWRC", _a_owrc);
        }
        if (DEBUG)
        {
            debug_str = "_a_dngn:   " + string_copy(_a_dungeon_name, 1, _LEN1) + ", _b_dngn:   " + string_copy(_b_dungeon_name, 1, _LEN1) + ", _c_dngn:   " + string_copy(_c_dungeon_name, 1, _LEN1);
            sdm(debug_str);
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        }
    }
    if (DEBUG)
    {
        sdm(" ");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), " ");
    }
    for (_i = 0; _i < _dl_a_dungeon_name_COUNT; _i++)
    {
        var _c_scene_name = ds_map_find_value(_dm_palette, hex_str(_i) + "_c_scene_name");
        var _palette = ds_map_find_value(_dm_palette, hex_str(_i) + "_palette");
        if (!is_undefined(_c_scene_name) && !is_undefined(_palette))
        {
            ds_map_set(dm_save_data, "_Palette_Rando" + _c_scene_name, _palette);
        }
    }
    ds_list_destroy(_dl_a_dungeon_name);
    _dl_a_dungeon_name = undefined;
    ds_list_destroy(_dl_b_dungeon_name);
    _dl_b_dungeon_name = undefined;
    ds_list_destroy(_dl_c_dungeon_name);
    _dl_c_dungeon_name = undefined;
    ds_map_destroy(_dm_music);
    _dm_music = undefined;
    ds_map_destroy(_dm_palette);
    _dm_palette = undefined;
}
if (SkillLocations_WILL_RANDOMIZE)
{
}
if (SpellCosts_WILL_RANDOMIZE)
{
    Rando_randomize_spell_costs();
}
if (SpellLocations_WILL_RANDOMIZE)
{
    random_set_seed(Rando_SEED);
    var _dl_spells = ds_list_create();
    ds_list_copy(_dl_spells, dl_SPELLS);
    var _dl_towns = ds_list_create();
    ds_list_copy(_dl_towns, dl_TOWN_NAMES);
    var _dl_options = ds_list_create();
    if (!ItemLocations_WILL_RANDOMIZE)
    {
        ds_list_add(_dl_options, "_Rauru", "_Ruto");
        var _spell_name = "_JUMP";
        var _town_name = ds_list_find_value(_dl_options, irandom(ds_list_size(_dl_options) - 1));
        ds_list_delete(_dl_spells, ds_list_find_index(_dl_spells, _spell_name));
        ds_list_delete(_dl_towns, ds_list_find_index(_dl_towns, _town_name));
        ds_list_delete(_dl_options, ds_list_find_index(_dl_options, _town_name));
        ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
        ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
        ds_list_add(_dl_options, "_Saria", "_Mido");
        _spell_name = "_FAIRY";
        _town_name = ds_list_find_value(_dl_options, irandom(ds_list_size(_dl_options) - 1));
        ds_list_delete(_dl_spells, ds_list_find_index(_dl_spells, _spell_name));
        ds_list_delete(_dl_towns, ds_list_find_index(_dl_towns, _town_name));
        ds_list_delete(_dl_options, ds_list_find_index(_dl_options, _town_name));
        ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
        ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
        if (QUEST_NUM == 2 && ds_list_find_index(_dl_spells, "_ENIGMA") != -1 && ds_list_find_index(_dl_towns, "_Bulblin") != -1)
        {
            ds_list_clear(_dl_options);
            _i = ds_list_size(_dl_towns) - 1;
            while (_i >= 0)
            {
                _town_name = ds_list_find_value(_dl_towns, _i);
                if (_town_name != "_Bulblin")
                {
                    ds_list_add(_dl_options, _town_name);
                }
                _i--;
            }
            if (ds_list_size(_dl_options))
            {
                _spell_name = "_ENIGMA";
                _town_name = ds_list_find_value(_dl_options, irandom(ds_list_size(_dl_options) - 1));
                ds_list_delete(_dl_spells, ds_list_find_index(_dl_spells, _spell_name));
                ds_list_delete(_dl_towns, ds_list_find_index(_dl_towns, _town_name));
                ds_list_delete(_dl_options, ds_list_find_index(_dl_options, _town_name));
                ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
                ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
            }
        }
    }
    else
    {
        var _spell_name = "_JUMP";
        var _town_name = choose("_Rauru", "_Ruto", "_Saria", "_Mido", "_Darunia", "_New_Kasuto", "_Old_Kasuto");
        ds_list_delete(_dl_spells, ds_list_find_index(_dl_spells, _spell_name));
        ds_list_delete(_dl_towns, ds_list_find_index(_dl_towns, _town_name));
        ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
        ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
        if (QUEST_NUM == 2 && irandom(7))
        {
            _spell_name = choose("_PROTECT", "_HEAL", "_FIRE", "_REFLECT", "_ENIGMA", "_THUNDER", "_SUMMON");
            _town_name = "_Bulblin";
            ds_list_delete(_dl_spells, ds_list_find_index(_dl_spells, _spell_name));
            ds_list_delete(_dl_towns, ds_list_find_index(_dl_towns, _town_name));
            ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
            ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
        }
    }
    ds_list_destroy(_dl_options);
    _dl_options = undefined;
    ds_list_shuffle(_dl_spells);
    _i = ds_list_size(_dl_spells) - 1;
    while (_i >= 0)
    {
        var _spell_name = ds_list_find_value(_dl_spells, _i);
        var _town_name = ds_list_find_value(_dl_towns, _i);
        ds_map_set(dm_save_data, _spell_name + "_Location", _town_name);
        ds_map_set(dm_save_data, _town_name + "_Spell", _spell_name);
        _i--;
    }
    if (DEBUG)
    {
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
        debug_str = "--- SPELL LOCATION RANDO ---";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        var _count = ds_list_size(dl_TOWN_NAMES);
        for (_i = 0; _i < _count; _i++)
        {
            var _town_name1 = ds_list_find_value(dl_TOWN_NAMES, _i);
            var _town_name2 = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name1 + "A"), _town_name1);
            var _spell_name = ds_map_find_value(dm_save_data, _town_name1 + "_Spell");
            debug_str = _spell_name;
            debug_str += string_repeat(" ", string_length("_THUNDER") - string_length(_spell_name));
            debug_str += (" is in " + _town_name1);
            debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name1));
            debug_str += (" which is in " + _town_name2);
            debug_str += string_repeat(" ", string_length("_Old_Kasuto") - string_length(_town_name2));
            debug_str += " vanilla overworld lacation";
            sdm(debug_str);
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        }
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
    ds_list_destroy(_dl_spells);
    _dl_spells = undefined;
}
var _i = ds_list_size(dl_SPELLS) - 1;
while (_i >= 0)
{
    var _spell_name = ds_list_find_value(dl_SPELLS, _i);
    var _town_name = string(ds_map_find_value(dm_save_data, _spell_name + "_Location"));
    var _loc_num = val(ds_map_find_value(dm_LOCATIONS, _town_name + "_Spell" + "_Location" + "_Num"), -1);
    ds_map_set(dm_save_data, _spell_name + "_Location" + "_Num", _loc_num);
    _i--;
}
if (ItemLocations_WILL_RANDOMIZE)
{
    global.RandoHints_enabled = ItemLocations_NPC_GIVE_HINTS || ItemLocations_ZELDA_HINT;
    save_game_pref();
    if (global.RandoHints_VER == 2)
    {
        Rando_prepare_hints();
    }
    dl_locnum_that_gave_prog = ds_list_create();
    Rando_randomize_items();
    Rando_generate_hints();
    ds_list_destroy(dl_locnum_that_gave_prog);
    dl_locnum_that_gave_prog = undefined;
    if (global.RandoHints_VER == 2)
    {
        ds_list_destroy(dl_hint_loc_nums_shuffled);
        dl_hint_loc_nums_shuffled = undefined;
        ds_list_destroy(dl_hint_items);
        dl_hint_items = undefined;
    }
}
ds_list_destroy(dl_TOWN_NAMES);
dl_TOWN_NAMES = undefined;
ds_map_destroy(dm_quest_puzzles);
dm_quest_puzzles = undefined;
ds_list_destroy(dl_location_NUMS);
dl_location_NUMS = undefined;
ds_list_destroy(dl_locations_remaining);
dl_locations_remaining = undefined;
ds_list_destroy(dl_qual_locations);
dl_qual_locations = undefined;
ds_list_destroy(dl_qual_locations_new);
dl_qual_locations_new = undefined;
ds_list_destroy(dl_qual_locations_dungeon);
dl_qual_locations_dungeon = undefined;
ds_list_destroy(dl_locations_taken);
dl_locations_taken = undefined;
ds_list_destroy(dl_locations1);
dl_locations1 = undefined;
ds_list_destroy(dl_SAFE_LOCATION_NUMS);
dl_SAFE_LOCATION_NUMS = undefined;
ds_list_destroy(dl_item_locations_remaining);
dl_item_locations_remaining = undefined;
ds_list_destroy(dl_item_location_NUMS);
dl_item_location_NUMS = undefined;
ds_list_destroy(dl_ITEMS);
dl_ITEMS = undefined;
ds_list_destroy(dl_items_placed);
dl_items_placed = undefined;
ds_list_destroy(dl_prog_guar_items);
dl_prog_guar_items = undefined;
ds_map_destroy(dm_pbag);
dm_pbag = undefined;
ds_list_destroy(dl_pbag_location_NUMS);
dl_pbag_location_NUMS = undefined;
ds_list_destroy(dl_PBAGS);
dl_PBAGS = undefined;
ds_list_destroy(dl_keys_placed);
dl_keys_placed = undefined;
ds_list_destroy(dl_key_location_NUMS);
dl_key_location_NUMS = undefined;
ds_list_destroy(dl_KEYS);
dl_KEYS = undefined;
ds_map_destroy(dm_KEYS);
dm_KEYS = undefined;
ds_list_destroy(dl_SPELLS);
dl_SPELLS = undefined;
ds_map_destroy(dm_spells);
dm_spells = undefined;
ds_list_destroy(dl_spells_placed);
dl_spells_placed = undefined;
ds_list_destroy(dl_spell_location_NUMS);
dl_spell_location_NUMS = undefined;
ds_list_destroy(dl_START_SPELLS);
dl_START_SPELLS = undefined;
ds_list_destroy(dl_spell_sequence_spells);
dl_spell_sequence_spells = undefined;
ds_list_destroy(dl_SKILLS);
dl_SKILLS = undefined;
ds_list_destroy(dl_skills_placed);
dl_skills_placed = undefined;
ds_list_destroy(dl_list1);
dl_list1 = undefined;
ds_list_destroy(dl_list2);
dl_list2 = undefined;
ds_list_destroy(dl_list3);
dl_list3 = undefined;
ds_list_destroy(dl_list4);
dl_list4 = undefined;
ds_grid_destroy(dg_1);
dg_1 = undefined;
