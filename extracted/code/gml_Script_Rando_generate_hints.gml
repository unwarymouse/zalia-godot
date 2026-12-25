var _dialogue = undefined;
var _dl_choices = ds_list_create();
var _item_id;
if (global.RandoHints_VER == 1)
{
    random_set_seed(Rando_SEED);
    var _dm_set_area_counts = ds_map_create();
    var _dl_set = ds_list_create();
    var _dl_area_choices = ds_list_create();
    var _dm_hint_location_requirements = ds_map_create();
    var _dl_item_loc_nums = ds_list_create();
    var _dl_HINT_NUMS = ds_list_create();
    var _dl_BOSS_NAMES = ds_list_create();
    ds_list_add(_dl_BOSS_NAMES, "HORSEHEAD", "HELMETHEAD", "REBONACK", "CAROCK", "GOOMA", "BARBA");
    ds_list_copy(_dl_item_loc_nums, dl_locnum_that_gave_prog);
    var _dl_ITEM_IDS = ds_list_create();
    ds_list_add(_dl_ITEM_IDS, "_MEAT", "_SHIELD", "_RING", "_PENDANT", "_SWORD");
    var _count = ds_list_size(_dl_ITEM_IDS);
    for (var _i = 0; _i < _count; _i++)
    {
        _item_id = ds_list_find_value(_dl_ITEM_IDS, _i);
        var _loc_num = val(ds_map_find_value(dm_save_data, _item_id + "_Location" + "_Num" + "_Randomized"));
        if (_loc_num && ds_list_find_index(_dl_item_loc_nums, _loc_num) == -1)
        {
            ds_list_add(_dl_item_loc_nums, _loc_num);
        }
    }
    ds_list_destroy(_dl_ITEM_IDS);
    _dl_ITEM_IDS = undefined;
    ds_list_clear(_dl_HINT_NUMS);
    var _count1 = val(ds_map_find_value(g.dm_RandoHints, "_Hint_Count"));
    for (var _i = 1; _i <= _count1; _i++)
    {
        ds_list_add(_dl_HINT_NUMS, _i);
    }
    ds_list_shuffle(_dl_HINT_NUMS);
    var _ITEM_COUNT = ds_list_size(_dl_item_loc_nums);
    for (var _i = 0; _i < _ITEM_COUNT; _i++)
    {
        var _loc_num = ds_list_find_value(_dl_item_loc_nums, _i);
        var _dk_loc = "_Location" + hex_str(_loc_num);
        _item_id = ds_map_find_value(dm_save_data, _dk_loc + "_Item" + "_ID" + "_Randomized");
        var _dk_spawn = ds_map_find_value(dm_save_data, _dk_loc + "_Spawn" + "_Datakey");
        if ((ItemLocations_ZELDA_HINT == 1 && _item_id == "_FLUTE") || (ItemLocations_ZELDA_HINT == 2 && _item_id == "_ALLKEY"))
        {
            continue;
        }
        ds_list_clear(_dl_choices);
        var _j = 1;
        while (1)
        {
            var _val = ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(_j++));
            if (is_undefined(_val))
            {
                break;
            }
            ds_list_add(_dl_choices, _val);
        }
        if (ds_list_size(_dl_choices))
        {
            ds_list_shuffle(_dl_choices);
            _dialogue = ds_list_find_value(_dl_choices, 0);
            if (DungeonBoss_WILL_RANDOMIZE && ds_list_size(_dl_choices) > 1 && area_is_dungeon(string_copy(_dk_spawn, 1, string_length("_WestA_"))))
            {
                _j = ds_list_size(_dl_BOSS_NAMES) - 1;
                while (_j >= 0)
                {
                    var _val = ds_list_find_value(_dl_BOSS_NAMES, _j);
                    _pos = string_pos(_val, _dialogue);
                    if (_pos)
                    {
                        _dialogue = ds_list_find_value(_dl_choices, 1);
                        break;
                    }
                    _j--;
                }
            }
            var _pos = string_pos("&", _dialogue);
            if (_pos)
            {
                var _val = string_upper(string_letters(_item_id));
                _dialogue = string_delete(_dialogue, _pos, 1);
                _dialogue = string_insert(_val, _dialogue, _pos);
            }
            ds_list_clear(_dl_area_choices);
            for (_j = 1; _j <= _count1; _j++)
            {
                var _qual = 0;
                var _area = ds_map_find_value(g.dm_RandoHints, hex_str(_j) + "_Area");
                if (!is_undefined(_area) && ds_list_find_index(_dl_set, _j) == -1 && ds_list_find_index(_dl_area_choices, _area) == -1)
                {
                    _qual = 1;
                    if (_qual)
                    {
                        ds_list_add(_dl_area_choices, _area);
                    }
                }
            }
            if (ds_list_size(_dl_area_choices))
            {
                ds_list_shuffle(_dl_area_choices);
                var _area = 0;
                _j = ds_list_size(_dl_area_choices) - 1;
                while (_j >= 0)
                {
                    var _area1 = ds_list_find_value(_dl_area_choices, _j);
                    if (_area1 == "_Other" || val(ds_map_find_value(_dm_set_area_counts, _area1)) < 3)
                    {
                        _area = _area1;
                        break;
                    }
                    _j--;
                }
                if (_area == 0)
                {
                    _area = ds_list_find_value(_dl_area_choices, 0);
                }
                for (_j = 0; _j < _count1; _j++)
                {
                    var _num = ds_list_find_value(_dl_HINT_NUMS, _j);
                    var _area1 = ds_map_find_value(g.dm_RandoHints, hex_str(_num) + "_Area");
                    var _val = ds_map_find_value(g.dm_RandoHints, hex_str(_num) + "_Dialogue" + "_Datakey");
                    if (ds_list_find_index(_dl_set, _num) == -1 && !is_undefined(_area1) && _area == _area1)
                    {
                        if (!is_undefined(_val))
                        {
                            var _count3 = val(ds_map_find_value(dm_save_data, "_Rando_Hint_Count")) + 1;
                            ds_map_set(dm_save_data, "_Rando_Hint_Count", _count3);
                            ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Dialogue" + "_Datakey", _val);
                            ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Dialogue", _dialogue);
                            ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Item", _item_id);
                            ds_map_set(dm_save_data, "_Rando_Hint" + _val + "_Hint" + "_Num", _count3);
                            ds_map_set(dm_save_data, "_Rando_Hint" + _val, _dialogue);
                            ds_list_add(_dl_set, _num);
                            ds_map_set(_dm_set_area_counts, _area, val(ds_map_find_value(_dm_set_area_counts, _area)) + 1);
                            debug_str = _item_id + string_repeat(" ", string_length("_BRACELET") - string_length(_item_id));
                            debug_str += (" hint dialogue '" + _dialogue + "' set to datakey " + _val);
                            sdm(debug_str);
                            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                            break;
                        }
                    }
                }
            }
        }
    }
    ds_list_destroy(_dl_item_loc_nums);
    _dl_item_loc_nums = undefined;
    ds_list_destroy(_dl_HINT_NUMS);
    _dl_HINT_NUMS = undefined;
    ds_list_destroy(_dl_BOSS_NAMES);
    _dl_BOSS_NAMES = undefined;
    ds_map_destroy(_dm_set_area_counts);
    _dm_set_area_counts = undefined;
    ds_map_destroy(_dm_hint_location_requirements);
    _dm_hint_location_requirements = undefined;
    ds_list_destroy(_dl_set);
    _dl_set = undefined;
    ds_list_destroy(_dl_area_choices);
    _dl_area_choices = undefined;
}
random_set_seed(Rando_SEED);
_dialogue = undefined;
switch (ItemLocations_ZELDA_HINT)
{
    case 1:
        _item_id = "_FLUTE";
        if (FLUTE_LOC_NUM)
        {
            ds_list_clear(_dl_choices);
            for (var _j = 1; _j <= 32; _j++)
            {
                var _val = ds_map_find_value(dm_LOCATIONS, hex_str(FLUTE_LOC_NUM) + "_Hint" + hex_str(_j));
                if (is_undefined(_val))
                {
                    break;
                }
                ds_list_add(_dl_choices, _val);
            }
            if (ds_list_size(_dl_choices))
            {
                ds_list_shuffle(_dl_choices);
                _dialogue = ds_list_find_value(_dl_choices, 0);
                var _pos = string_pos("&", _dialogue);
                if (_pos)
                {
                    var _val = string_upper(string_letters(_item_id));
                    _dialogue = string_delete(_dialogue, _pos, 1);
                    _dialogue = string_insert(_val, _dialogue, _pos);
                }
            }
        }
        break;
    case 2:
        _item_id = "_ALLKEY";
        if (ALLKEY_LOC_NUM)
        {
            ds_list_clear(_dl_choices);
            for (var _j = 1; _j <= 32; _j++)
            {
                var _val = ds_map_find_value(dm_LOCATIONS, hex_str(ALLKEY_LOC_NUM) + "_Hint" + hex_str(_j));
                if (is_undefined(_val))
                {
                    break;
                }
                ds_list_add(_dl_choices, _val);
            }
            if (ds_list_size(_dl_choices))
            {
                ds_list_shuffle(_dl_choices);
                _dialogue = ds_list_find_value(_dl_choices, 0);
                var _pos = string_pos("&", _dialogue);
                if (_pos)
                {
                    var _val = string_upper(string_letters(_item_id));
                    _dialogue = string_delete(_dialogue, _pos, 1);
                    _dialogue = string_insert(_val, _dialogue, _pos);
                }
            }
        }
        break;
    case 3:
        var _town_name = string(val(ds_map_find_value(dm_save_data, "_JUMP_Location")));
        var _OVERWORLD_TOWN = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "A"), _town_name);
        _item_id = "_JUMP";
        ds_list_clear(_dl_choices);
        switch (_town_name)
        {
            case "_Rauru":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN RAURU.");
                if (isVal(_OVERWORLD_TOWN, "_Rauru", "_Ruto"))
                {
                    ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<NEARBY<TOWN.");
                }
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<FOREST<TOWN.");
                break;
            case "_Ruto":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN RUTO.");
                ds_list_add(_dl_choices, "YOU NEED<THE TROPHY<FOR THE<JUMP SPELL");
                if (isVal(_OVERWORLD_TOWN, "_Rauru", "_Ruto"))
                {
                    ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<NEARBY<TOWN.");
                }
                break;
            case "_Saria":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN SARIA.");
                ds_list_add(_dl_choices, "YOU NEED<THE MIRROR<FOR THE<JUMP SPELL");
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<CURSED<TOWN.");
                break;
            case "_Mido":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN MIDO.");
                ds_list_add(_dl_choices, "YOU NEED<THE FLOWER<FOR THE<JUMP SPELL");
                break;
            case "_Darunia":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN DARUNIA");
                ds_list_add(_dl_choices, "YOU NEED<THE CHILD<FOR THE<JUMP SPELL");
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<CURSED<TOWN.");
                break;
            case "_New_Kasuto":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN<NEW KASUTO");
                ds_list_add(_dl_choices, "YOU NEED<THE HAMMER<FOR THE<JUMP SPELL");
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<KASUTO<TOWN.");
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<FOREST<TOWN.");
                break;
            case "_Old_Kasuto":
                ds_list_add(_dl_choices, "THE JUMP<SPELL IS<IN<OLD KASUTO");
                ds_list_add(_dl_choices, "YOU NEED<THE CROSS<FOR THE<JUMP SPELL");
                ds_list_add(_dl_choices, "JUMP SPELL<IS IN A<KASUTO<TOWN.");
                break;
        }
        if (ds_list_size(_dl_choices))
        {
            ds_list_shuffle(_dl_choices);
            _dialogue = ds_list_find_value(_dl_choices, 0);
        }
        break;
}
if (!is_undefined(_dialogue))
{
    var _count3 = val(ds_map_find_value(dm_save_data, "_Rando_Hint_Count")) + 1;
    ds_map_set(dm_save_data, "_Rando_Hint_Count", _count3);
    var _DIALOGUE_DK = "_Zelda_Hint";
    ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Dialogue" + "_Datakey", _DIALOGUE_DK);
    ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Dialogue", _dialogue);
    ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count3) + "_Item", _item_id);
    ds_map_set(dm_save_data, "_Rando_Hint" + _DIALOGUE_DK + "_Hint" + "_Num", _count3);
    ds_map_set(dm_save_data, "_Rando_Hint" + _DIALOGUE_DK, _dialogue);
    ds_map_set(dm_save_data, "_Zelda_Hint_Dialogue", _dialogue);
}
ds_list_destroy(_dl_choices);
_dl_choices = undefined;
