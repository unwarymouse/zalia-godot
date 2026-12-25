var _a = 0;
var _LOC_NUM = argument[_a++];
var _ITEM_ID = string(argument[_a++]);
var _ITEM_TYPE = _ITEM_ID;
if (string_pos("_HEART", _ITEM_ID))
{
    _ITEM_TYPE = "_HEART";
}
else if (string_pos("_MAGIC", _ITEM_ID))
{
    _ITEM_TYPE = "_MAGIC";
}
else if (string_pos("_1UP", _ITEM_ID))
{
    _ITEM_TYPE = "_1UP";
}
else if (string_pos("_PBAG", _ITEM_ID))
{
    _ITEM_TYPE = "_PBAG";
}
else if (string_pos("_KEY", _ITEM_ID))
{
    _ITEM_TYPE = "_KEY";
}
var _is_already_placed = 0;
var _IS_SPELL = Rando_is_spell(_ITEM_ID);
if (_IS_SPELL)
{
    if (ds_list_find_index(dl_spells_placed, _ITEM_ID) == -1)
    {
        ds_list_add(dl_spells_placed, _ITEM_ID);
    }
    else
    {
        _is_already_placed = 1;
    }
}
else if (string_pos("_KEY", _ITEM_ID))
{
    if (ds_list_find_index(dl_keys_placed, _ITEM_ID) == -1)
    {
        ds_list_add(dl_keys_placed, _ITEM_ID);
    }
    else
    {
        _is_already_placed = 1;
    }
}
else
{
    if (ds_list_find_index(dl_items_placed, _ITEM_ID) == -1)
    {
        ds_list_add(dl_items_placed, _ITEM_ID);
    }
    else
    {
        _is_already_placed = 1;
    }
    if (!_is_already_placed)
    {
        switch (_ITEM_ID)
        {
            case "_FLUTE":
                FLUTE_LOC_NUM = _LOC_NUM;
                break;
            case "_ALLKEY":
                if (CONTROL_ALLKEY == 1)
                {
                    ALLKEY_LOC_NUM = _LOC_NUM;
                }
                break;
        }
    }
}
if (_is_already_placed)
{
    sdm("*** " + _ITEM_ID + " HAS ALREADY BEEN PLACED!! ***");
    return 0;
}
if (_ITEM_TYPE == "_HEART")
{
    if (ds_list_find_index(dl_placed_containers_hp, _ITEM_ID) == -1)
    {
        ds_list_add(dl_placed_containers_hp, _ITEM_ID);
    }
}
if (_ITEM_TYPE == "_MAGIC")
{
    if (ds_list_find_index(dl_placed_containers_mp, _ITEM_ID) == -1)
    {
        ds_list_add(dl_placed_containers_mp, _ITEM_ID);
    }
}
var _DATAKEY = "_Location" + hex_str(_LOC_NUM);
var _SPAWN_DATAKEY = val(ds_map_find_value(dm_LOCATIONS, hex_str(_LOC_NUM) + "_Spawn" + "_Datakey"), "undefined");
var _RM_NAME = val(ds_map_find_value(dm_LOCATIONS, hex_str(_LOC_NUM) + "_Rm" + "_Name"), "undefined");
ds_map_set(dm_save_data, _DATAKEY + "_Spawn" + "_Datakey", _SPAWN_DATAKEY);
ds_map_set(dm_save_data, _DATAKEY + "_Item" + "_ID" + "_Randomized", _ITEM_ID);
ds_map_set(dm_save_data, _SPAWN_DATAKEY + "_Item" + "_ID" + "_Randomized", _ITEM_ID);
ds_map_set(dm_save_data, _ITEM_ID + "_Location" + "_Num" + "_Randomized", _LOC_NUM);
if (_IS_SPELL)
{
    var _TOWN_NAME = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Town" + "_Name"));
    if (ds_list_find_index(dl_TOWN_NAMES, _TOWN_NAME) != -1)
    {
        ds_map_set(dm_save_data, _DATAKEY + "_Spell", val(ds_map_find_value(dm_save_data, _TOWN_NAME + "_Spell"), "undefined"));
        ds_map_set(dm_save_data, _ITEM_ID + "_Location", _TOWN_NAME);
        ds_map_set(dm_save_data, _ITEM_ID + "_Town" + "_Name", _TOWN_NAME);
        ds_map_set(dm_save_data, _DATAKEY + "_Town" + "_Name", _TOWN_NAME);
    }
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    debug_str = "SPELL  " + _ITEM_ID + "  PLACED!";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    return 1;
}
placement_num++;
var _OBJ_NAME = val(ds_map_find_value(g.dm_ITEM, _ITEM_TYPE + "_Object" + "_Name"), "NONE");
var _OBJ = val(ds_map_find_value(g.dm_ITEM, _ITEM_TYPE + "_Object"), -4);
var _ITEM_BIT = val(ds_map_find_value(g.dm_ITEM, _ITEM_TYPE + "_Bit"));
var _CAN_PRINT_DEBUG = _ITEM_TYPE == "_KEY" || KeyLocations_WILL_RANDOMIZE;
if (DEBUG)
{
    debug_str = "$" + hex_str(placement_num) + ". ";
    debug_str += ("loc_num $" + hex_str(_LOC_NUM) + ": ");
    debug_str += "#(";
    debug_str += _ITEM_ID;
    debug_str += ")#";
    debug_str += string_repeat(" ", max(0, 10 - string_length(_ITEM_ID)));
    debug_str += ".  ";
    debug_str += _RM_NAME;
    debug_str += (" - " + val(ds_map_find_value(dm_LOCATIONS, hex_str(_LOC_NUM) + "_Description"), "location?"));
    if (_CAN_PRINT_DEBUG)
    {
        sdm(debug_str);
    }
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
}
if (global.RandoHints_VER == 2 && ds_list_find_index(dl_hint_items, _ITEM_ID) != -1)
{
    if (!KeyLocations_WILL_RANDOMIZE || _ITEM_ID != "_ALLKEY")
    {
        if (QUEST_NUM == 2 || _ITEM_ID != "_MASK")
        {
            if (ItemLocations_ZELDA_HINT == 0 || ItemLocations_ZELDA_HINT == 3 || (ItemLocations_ZELDA_HINT == 1 && _ITEM_ID != "_FLUTE") || (ItemLocations_ZELDA_HINT == 2 && _ITEM_ID != "_ALLKEY"))
            {
                var _HINT_LOCATION_COUNT = ds_list_size(dl_hint_loc_nums_shuffled);
                if (_HINT_LOCATION_COUNT)
                {
                    var _hint_was_set = 0;
                    for (var _i = 0; _i < _HINT_LOCATION_COUNT; _i++)
                    {
                        var _hint_num = ds_list_find_value(dl_hint_loc_nums_shuffled, _i);
                        var _hint_scene = ds_map_find_value(g.dm_RandoHints, hex_str(_hint_num) + "_Rm" + "_Name");
                        var _scene_hint_num = ds_map_find_value(g.dm_RandoHints, hex_str(_hint_num) + "_Scene" + "_Hint" + "_Num");
                        var _normal_dialogue_dk = ds_map_find_value(g.dm_RandoHints, hex_str(_hint_num) + "_Dialogue" + "_Datakey");
                        var _hint_dialogue = ds_map_find_value(dm_LOCATIONS, hex_str(_LOC_NUM) + "_ChosenHintDialogue");
                        if (!is_undefined(_hint_scene) && !is_undefined(_scene_hint_num) && !is_undefined(_normal_dialogue_dk) && !is_undefined(_hint_dialogue))
                        {
                            var _idx = ds_list_find_index(dl_items_placed, _ITEM_ID);
                            if (_idx != -1)
                            {
                                ds_list_delete(dl_items_placed, _idx);
                            }
                            if (Rando_is_qual_hint_location(_hint_scene, _scene_hint_num))
                            {
                                var _pos = string_pos("&", _hint_dialogue);
                                if (_pos)
                                {
                                    var _val = string_upper(string_letters(_ITEM_ID));
                                    _hint_dialogue = string_delete(_hint_dialogue, _pos, 1);
                                    _hint_dialogue = string_insert(_val, _hint_dialogue, _pos);
                                }
                                var _count = val(ds_map_find_value(dm_save_data, "_Rando_Hint_Count")) + 1;
                                ds_map_set(dm_save_data, "_Rando_Hint_Count", _count);
                                ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count) + "_Dialogue" + "_Datakey", _normal_dialogue_dk);
                                ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count) + "_Dialogue", _hint_dialogue);
                                ds_map_set(dm_save_data, "_Rando_Hint" + hex_str(_count) + "_Item", _ITEM_ID);
                                ds_map_set(dm_save_data, "_Rando_Hint" + _normal_dialogue_dk + "_Hint" + "_Num", _count);
                                ds_map_set(dm_save_data, "_Rando_Hint" + _normal_dialogue_dk, _hint_dialogue);
                                _hint_was_set = 1;
                                ds_list_delete(dl_hint_loc_nums_shuffled, _i);
                                debug_str = _ITEM_ID + string_repeat(" ", string_length("_BRACELET") - string_length(_ITEM_ID));
                                debug_str += (" hint dialogue '" + _hint_dialogue + "' set to datakey " + _normal_dialogue_dk + ". Hint location id: " + _hint_scene + hex_str(_scene_hint_num));
                                show_debug_message(debug_str);
                                ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                                show_debug_message("");
                                ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
                            }
                            if (ds_list_find_index(dl_items_placed, _ITEM_ID) == -1)
                            {
                                ds_list_add(dl_items_placed, _ITEM_ID);
                            }
                            if (_hint_was_set)
                            {
                                break;
                            }
                        }
                    }
                    if (!_hint_was_set)
                    {
                        show_debug_message("");
                        show_debug_message("!!! WARNING !!!  [" + _ITEM_ID + "]  DID NOT GET A HINT !!!");
                        show_debug_message("");
                    }
                }
            }
        }
    }
}
if (DEBUG && DEBUG_extra_line1)
{
    var _count = ds_list_size(dl_items_placed) + ds_list_size(dl_keys_placed);
    if (_count && !(_count & 3))
    {
        if (_CAN_PRINT_DEBUG)
        {
            sdm("");
        }
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (CONTROL_ALLKEY == 2 && ALLKEY_LOC_NUM && !KeyLocations_WILL_RANDOMIZE && _ITEM_ID != "_ALLKEY" && ds_list_find_index(dl_items_placed, "_ALLKEY") == -1)
{
    var _loc_num = ALLKEY_LOC_NUM;
    var _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"), "undefined");
    if (Rando_is_qual_location(_loc_id) && Rando_set_data_1a(_loc_num, "_ALLKEY"))
    {
        var _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
        if (_idx != -1)
        {
            ds_list_delete(dl_locations_remaining, _idx);
        }
    }
}
if (KeyLocations_WILL_RANDOMIZE && _ITEM_ID != "_ALLKEY" && ds_list_find_index(dl_items_placed, "_ALLKEY") == -1)
{
    var _loc_num = val(ds_map_find_value(dm_LOCATIONS, "_ALLKEY_Location_Num"));
    var _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"), "undefined");
    if (Rando_is_qual_location(_loc_id))
    {
        Rando_set_data_1a(_loc_num, "_ALLKEY");
    }
}
if (KeyLocations_WILL_RANDOMIZE && !FallingKey_item_placed && FallingKey_LOC_NUM != _LOC_NUM && FallingKey_ITEM_ID != _ITEM_ID)
{
    var _FallingKey_item_id = undefined;
    if (ItemLocations_INCLUDE_PBAG && irandom(1))
    {
        var _i = ds_list_size(dl_ItemPool_C) - 1;
        while (_i >= 0)
        {
            if (ds_list_find_index(dl_PBAGS, ds_list_find_value(dl_ItemPool_C, _i)) != -1)
            {
                _FallingKey_item_id = ds_list_find_value(dl_ItemPool_C, _i);
                break;
            }
            _i--;
        }
    }
    if (is_undefined(_FallingKey_item_id) && ds_list_size(dl_remaining_keys))
    {
        _FallingKey_item_id = ds_list_find_value(dl_remaining_keys, 0);
    }
    if (is_undefined(_FallingKey_item_id) && !is_undefined(FallingKey_ITEM_ID) && ds_list_size(dl_remaining_keys) && ds_list_find_index(dl_remaining_keys, FallingKey_ITEM_ID) != -1)
    {
        _FallingKey_item_id = FallingKey_ITEM_ID;
    }
    if (!is_undefined(_FallingKey_item_id) && Rando_is_qual_location(FallingKey_LOC_ID, _FallingKey_item_id) && Rando_set_data_1a(FallingKey_LOC_NUM, _FallingKey_item_id))
    {
        FallingKey_item_placed = 1;
        var _idx = ds_list_find_index(dl_ItemPool_C, _FallingKey_item_id);
        if (_idx != -1)
        {
            ds_list_delete(dl_ItemPool_C, _idx);
        }
        _idx = ds_list_find_index(dl_remaining_keys, _FallingKey_item_id);
        if (_idx != -1)
        {
            ds_list_delete(dl_remaining_keys, _idx);
        }
    }
}
if (ds_list_find_index(dl_ItemPool_A, _ITEM_ID) != -1)
{
    ds_list_copy(dl_qualified_locations_old, dl_qualified_locations);
}
return 1;
