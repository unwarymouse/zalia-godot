var _something_was_placed = 0;
var _rando_step = 0;
var _dl_placed_items = ds_list_create();
var _dl_placed_keys = ds_list_create();
dl_placed_containers_hp = ds_list_create();
dl_placed_containers_mp = ds_list_create();
DEBUG_extra_line1 = 0;
if (CONTROL_ALLKEY == 2 && !KeyLocations_WILL_RANDOMIZE)
{
    ds_list_clear(dl_loc_num_options);
    _i = ds_list_size(dl_locations_remaining) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(dl_locations_remaining, _i);
        var _val1 = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating"));
        var _val2 = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Obscure"), -1);
        var _count = 0;
        if (_val1 && _val2 != -1)
        {
            switch (_val2)
            {
                default:
                    switch (_val1)
                    {
                        case 1:
                            _count = 4;
                            break;
                        case 2:
                            _count = 12;
                            break;
                        case 3:
                            _count = 14;
                            break;
                        case 4:
                            _count = 16;
                            break;
                        case 5:
                            _count = 18;
                            break;
                    }
                    break;
                case 2:
                    _count = 3;
                    break;
                case 3:
                    _count = 1;
                    break;
            }
            repeat (_count)
            {
                ds_list_add(dl_loc_num_options, _loc_num);
            }
        }
        _i--;
    }
    if (ds_list_size(dl_loc_num_options))
    {
        ds_list_shuffle(dl_loc_num_options);
        ALLKEY_LOC_NUM = ds_list_find_value(dl_loc_num_options, 0);
        sdm("ALLKEY location chosen: $" + hex_str(ALLKEY_LOC_NUM) + ", rm: " + string(val(ds_map_find_value(dm_LOCATIONS, hex_str(ALLKEY_LOC_NUM) + "_Rm" + "_Name"))) + " - " + string(val(ds_map_find_value(dm_LOCATIONS, hex_str(ALLKEY_LOC_NUM) + "_Description"))));
        sdm("");
    }
}
Rando_sweep_combo(2);
if (!Rando_is_qual_location("_Mido"))
{
    if (DEBUG)
    {
        repeat (2)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
        debug_str = "++++++++  STEP $" + hex_str(++_rando_step) + ": Placing the fewest items that adds the most progression  ++++++++";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        repeat (1)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
    Rando_randomize_items_1a();
    if (DEBUG)
    {
        debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
        debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
        debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
        repeat (2)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
        repeat (2)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
}
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "++++++++  STEP $" + hex_str(++_rando_step) + ": Place progression items  ++++++++";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (1)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
var _item_id_can_add_progression = 0;
var _MAX_COUNT = ds_list_size(dl_prog1) << 4;
for (_i = 0; _i < _MAX_COUNT; _i++)
{
    if (_i && !_something_was_placed)
    {
        break;
    }
    _something_was_placed = 0;
    if (!ds_list_size(dl_prog1) || !ds_list_size(dl_locations_remaining))
    {
        break;
    }
    ds_list_copy(dl_prog2, dl_prog1);
    var _j = ds_list_size(dl_prog2) - 1;
    while (_j >= 0)
    {
        var _item_id = ds_list_find_value(dl_prog2, _j);
        if (ds_list_find_index(dl_items_placed, _item_id) != -1)
        {
        }
        else
        {
            Rando_set_loc_num_options(_item_id);
            _item_id_can_add_progression = 0;
            if (ds_list_size(dl_qualified_locations))
            {
                var _town_name = val(ds_map_find_value(dm_spell_quest, _item_id + "_Town" + "_Name"));
                var _spell_name = val(ds_map_find_value(dm_save_data, string(_town_name) + "_Spell"));
                if (ds_list_find_index(dl_prog_spells, _spell_name) != -1 && Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "A"))))
                {
                    _item_id_can_add_progression = 1;
                }
                else
                {
                    ds_list_copy(_dl_placed_items, dl_items_placed);
                    ds_list_add(dl_items_placed, _item_id);
                    ds_list_copy(_dl_placed_keys, dl_keys_placed);
                    Rando_place_keys(0, 0);
                    var _k = ds_list_size(dl_locations_remaining) - 1;
                    while (_k >= 0)
                    {
                        var _loc_num = ds_list_find_value(dl_locations_remaining, _k);
                        _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"));
                        if (ds_list_find_index(dl_qualified_locations, _loc_num) == -1 && Rando_is_qual_location(string(_loc_id)))
                        {
                            _item_id_can_add_progression = 1;
                            break;
                        }
                        _k--;
                    }
                    ds_list_copy(dl_items_placed, _dl_placed_items);
                    ds_list_copy(dl_keys_placed, _dl_placed_keys);
                }
            }
            if (_item_id_can_add_progression && ds_list_size(dl_loc_num_options))
            {
                ds_list_shuffle(dl_loc_num_options);
                var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
                if (Rando_set_data_1a(_loc_num, _item_id))
                {
                    _something_was_placed = 1;
                    ds_list_add(dl_locnum_that_gave_prog, _loc_num);
                    var _idx = ds_list_find_index(dl_prog1, _item_id);
                    if (_idx != -1)
                    {
                        ds_list_delete(dl_prog1, _idx);
                    }
                    _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                    if (_idx != -1)
                    {
                        ds_list_delete(dl_locations_remaining, _idx);
                    }
                    Rando_sweep_combo(2);
                    if (CONTAINER_METHOD == 2)
                    {
                        Rando_place_container_pieces(1, 1);
                    }
                }
                else
                {
                }
            }
        }
        _j--;
    }
}
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (DEBUG)
{
    debug_str = "All items that could've given progression have been placed.";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
}
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "++++++++  STEP $" + hex_str(++_rando_step) + ": Since keys can be progression, place all remaining keys  ++++++++";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (1)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
var _count1 = ds_list_size(dl_remaining_keys);
Rando_place_keys(_count1, 1);
if (DEBUG && ds_list_size(dl_remaining_keys) != _count1)
{
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (CONTROL_ALLKEY == 1 && !KeyLocations_WILL_RANDOMIZE)
{
    var _item_id = "_ALLKEY";
    if (ds_list_find_index(dl_prog1, _item_id) == -1 && ds_list_find_index(dl_items_placed, _item_id) == -1)
    {
        Rando_set_loc_num_options(_item_id);
        if (ds_list_size(dl_loc_num_options))
        {
            ds_list_shuffle(dl_loc_num_options);
            var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
            if (Rando_set_data_1a(_loc_num, _item_id))
            {
                var _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                if (_idx != -1)
                {
                    ds_list_delete(dl_locations_remaining, _idx);
                }
                if (DEBUG)
                {
                    var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"));
                    var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
                    _loc_id = string(_rm_name) + hex_str(_item_num);
                    if (!Rando_is_qual_location(_loc_id, _item_id))
                    {
                        sdm("ALL PROGRESSION ITEMS HAVE BEEN PLACED BUT Rando_is_qual_location() THINKS YOU CANT GET TO:  " + _loc_id + " FOR ITEM " + _item_id);
                    }
                }
                Rando_sweep_spells();
                Rando_sweep_skills();
                Rando_place_keys(ds_list_size(dl_remaining_keys), 1);
            }
        }
    }
}
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "++++++++  STEP $" + hex_str(++_rando_step) + ": Place any potential remaining items that are still in the progression pool  ++++++++";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (1)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
_count1 = ds_list_size(dl_locations_remaining);
var _count2 = ds_list_size(dl_prog1);
var _count3 = ds_list_size(dl_remaining_keys);
ds_list_copy(dl_list1, dl_prog1);
var _i = ds_list_size(dl_list1) - 1;
while (_i >= 0)
{
    var _item_id = ds_list_find_value(dl_list1, _i);
    if (ds_list_find_index(dl_items_placed, _item_id) == -1)
    {
        Rando_set_loc_num_options(_item_id);
        if (ds_list_size(dl_loc_num_options))
        {
            ds_list_shuffle(dl_loc_num_options);
            var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
            if (Rando_set_data_1a(_loc_num, _item_id))
            {
                var _idx = ds_list_find_index(dl_prog1, _item_id);
                if (_idx != -1)
                {
                    ds_list_delete(dl_prog1, _idx);
                }
                _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                if (_idx != -1)
                {
                    ds_list_delete(dl_locations_remaining, _idx);
                }
                if (DEBUG)
                {
                    var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"));
                    var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
                    _loc_id = string(_rm_name) + hex_str(_item_num);
                    if (!Rando_is_qual_location(_loc_id, _item_id))
                    {
                        sdm("Rando_is_qual_location() THINKS YOU CANT GET TO:  " + _loc_id + " FOR ITEM " + _item_id);
                    }
                }
                Rando_sweep_spells();
                Rando_sweep_skills();
                if (CONTAINER_METHOD == 2)
                {
                    Rando_place_container_pieces(1, 1);
                }
            }
        }
    }
    _i--;
}
Rando_sweep_spells();
Rando_sweep_skills();
Rando_place_keys(ds_list_size(dl_remaining_keys), 1);
if (DEBUG && (_count1 != ds_list_size(dl_locations_remaining) || _count2 != ds_list_size(dl_prog1) || _count3 != ds_list_size(dl_remaining_keys)))
{
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (1)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (ds_list_size(dl_prog1))
{
    _i = ds_list_size(dl_prog1) - 1;
    while (_i >= 0)
    {
        var _item_id = ds_list_find_value(dl_prog1, _i);
        if (ds_list_find_index(dl_items_placed, _item_id) == -1 && ds_list_find_index(dl_ItemPool_C, _item_id) == -1)
        {
            ds_list_add(dl_ItemPool_C, _item_id);
        }
        _i--;
    }
    ds_list_shuffle(dl_ItemPool_C);
}
if (DEBUG)
{
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "++++++++  STEP $" + hex_str(++_rando_step) + ": Place ALL remaining items  ++++++++";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (1)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
DEBUG_extra_line1 = 1;
var _dl_remaining_items = ds_list_create();
_count1 = ds_list_size(dl_locations_remaining);
_count2 = ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C);
_count3 = ds_list_size(dl_remaining_keys);
if (isVal(CONTAINER_METHOD, 1, 2, 3))
{
    ds_list_copy(_dl_remaining_items, dl_ItemPool_C);
    _i = ds_list_size(_dl_remaining_items) - 1;
    while (_i >= 0)
    {
        if (!ds_list_size(dl_locations_remaining))
        {
            break;
        }
        var _item_id = ds_list_find_value(_dl_remaining_items, _i);
        if (string_pos("_HEART", _item_id) || string_pos("_MAGIC", _item_id))
        {
            ds_list_clear(dl_loc_num_options);
            var _j = ds_list_size(dl_locations_remaining) - 1;
            while (_j >= 0)
            {
                var _loc_num = ds_list_find_value(dl_locations_remaining, _j);
                _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"));
                if (Rando_is_qual_location(string(_loc_id), _item_id))
                {
                    var _val = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Obscure"), -1);
                    var _count;
                    if (_val == 0)
                    {
                        _count = 3;
                    }
                    else
                    {
                        _count = 1;
                    }
                    repeat (_count)
                    {
                        ds_list_add(dl_loc_num_options, _loc_num);
                    }
                }
                _j--;
            }
            if (ds_list_size(dl_loc_num_options))
            {
                ds_list_shuffle(dl_loc_num_options);
                var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
                if (Rando_set_data_1a(_loc_num, _item_id))
                {
                    var _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                    if (_idx != -1)
                    {
                        ds_list_delete(dl_locations_remaining, _idx);
                    }
                    _idx = ds_list_find_index(dl_ItemPool_C, _item_id);
                    if (_idx != -1)
                    {
                        ds_list_delete(dl_ItemPool_C, _idx);
                    }
                    if (DEBUG)
                    {
                        var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"));
                        var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
                        _loc_id = string(_rm_name) + hex_str(_item_num);
                        if (!Rando_is_qual_location(_loc_id, _item_id))
                        {
                            sdm("ALL PROGRESSION ITEMS HAVE BEEN PLACED BUT Rando_is_qual_location() THINKS YOU CANT GET TO:  " + _loc_id + " FOR ITEM " + _item_id);
                        }
                    }
                }
            }
        }
        _i--;
    }
}
ds_list_copy(_dl_remaining_items, dl_ItemPool_C);
_i = ds_list_size(_dl_remaining_items) - 1;
while (_i >= 0)
{
    if (!ds_list_size(dl_locations_remaining))
    {
        break;
    }
    var _loc_num = ds_list_find_value(dl_locations_remaining, 0);
    var _item_id = ds_list_find_value(_dl_remaining_items, _i);
    if (Rando_set_data_1a(_loc_num, _item_id))
    {
        var _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
        if (_idx != -1)
        {
            ds_list_delete(dl_locations_remaining, _idx);
        }
        _idx = ds_list_find_index(dl_ItemPool_C, _item_id);
        if (_idx != -1)
        {
            ds_list_delete(dl_ItemPool_C, _idx);
        }
        if (DEBUG)
        {
            var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"));
            var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
            _loc_id = string(_rm_name) + hex_str(_item_num);
            if (!Rando_is_qual_location(_loc_id, _item_id))
            {
                sdm("ALL PROGRESSION ITEMS HAVE BEEN PLACED BUT Rando_is_qual_location() THINKS YOU CANT GET TO:  " + _loc_id + " FOR ITEM " + _item_id);
            }
        }
    }
    _i--;
}
if (DEBUG && (_count1 != ds_list_size(dl_locations_remaining) || _count2 != (ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)) || _count3 != ds_list_size(dl_remaining_keys)))
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "All items should now be placed.";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
_count1 = ds_list_size(dl_locations_remaining);
_count2 = ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C);
_count3 = ds_list_size(dl_remaining_keys);
Rando_sweep_spells();
Rando_sweep_skills();
Rando_place_keys(ds_list_size(dl_remaining_keys), 1);
if (DEBUG && (_count1 != ds_list_size(dl_locations_remaining) || _count2 != (ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)) || _count3 != ds_list_size(dl_remaining_keys)))
{
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
}
if (DEBUG)
{
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    var _count = ds_list_size(dl_ItemPool_C);
    debug_str = "Remaining Items COUNT $" + hex_str(_count);
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    for (_i = 0; _i < _count; _i++)
    {
        debug_str = "item " + ds_list_find_value(dl_ItemPool_C, _i) + "  did NOT get placed!";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    _count = ds_list_size(dl_locations_remaining);
    debug_str = "Remaining Locations COUNT $" + hex_str(_count);
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    for (_i = 0; _i < _count; _i++)
    {
        var _loc_num = ds_list_find_value(dl_locations_remaining, _i);
        var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"));
        var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
        _loc_id = string(_rm_name) + hex_str(_item_num);
        debug_str = "loc_num $" + hex_str(_loc_num) + ", loc_id " + _loc_id + "  did NOT get used!";
        debug_str += ("  - " + val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Description"), "location?"));
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    _count = ds_list_size(dl_remaining_keys);
    debug_str = "Remaining Keys COUNT $" + hex_str(_count);
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    for (_i = 0; _i < _count; _i++)
    {
        debug_str = "key " + ds_list_find_value(dl_remaining_keys, _i) + "  did NOT get placed!";
        sdm(debug_str);
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    }
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
}
ds_list_destroy(dl_placed_containers_hp);
dl_placed_containers_hp = undefined;
ds_list_destroy(dl_placed_containers_mp);
dl_placed_containers_mp = undefined;
ds_list_destroy(_dl_placed_items);
_dl_placed_items = undefined;
ds_list_destroy(_dl_placed_keys);
_dl_placed_keys = undefined;
ds_list_destroy(_dl_remaining_items);
_dl_remaining_items = undefined;
