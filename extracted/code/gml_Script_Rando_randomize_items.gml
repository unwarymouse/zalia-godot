random_set_seed(Rando_SEED);
var _something_was_placed = 0;
var _rando_step = 0;
placement_num = 0;
CONTAINER_METHOD = 3;
CONTROL_ALLKEY = 2;
ALLKEY_LOC_NUM = 0;
var _ALLKEY_RANDOM_VALUE;
if (CONTROL_ALLKEY == 1)
{
    _ALLKEY_RANDOM_VALUE = irandom(99);
}
else
{
    _ALLKEY_RANDOM_VALUE = 0;
}
FLUTE_LOC_NUM = 0;
var _dm = ds_map_create();
dl_qualified_locations = ds_list_create();
dl_qualified_locations_old = ds_list_create();
dl_qualified_locations_new = ds_list_create();
dl_loc_cats = ds_list_create();
dl_loc_num_options = ds_list_create();
dl_prog1 = ds_list_create();
dl_prog2 = ds_list_create();
dm_spell_quest = ds_map_create();
FallingKey_LOC_NUM = val(ds_map_find_value(dm_LOCATIONS, FallingKey_ITEM_ID + "_Location" + "_Num"), FallingKey_LOC_NUM);
FallingKey_LOC_ID = val(ds_map_find_value(dm_LOCATIONS, hex_str(FallingKey_LOC_NUM) + "_Location" + "_ID"), "undefined");
dl_prog_spells = ds_list_create();
ds_list_add(dl_prog_spells, "_JUMP", "_FAIRY", "_FIRE", "_REFLECT", "_ENIGMA", "_THUNDER");
if (QUEST_NUM == 2)
{
    ds_list_add(dl_prog_spells, "_SUMMON");
}
var _i = ds_list_size(dl_spell_sequence_spells) - 1;
while (_i >= 0)
{
    var _spell_name = ds_list_find_value(dl_spell_sequence_spells, _i);
    if (ds_list_find_index(dl_prog_spells, _spell_name) == -1)
    {
        ds_list_add(dl_prog_spells, _spell_name);
    }
    _i--;
}
required_spell = 0;
dl_remaining_keys = ds_list_create();
ds_list_copy(dl_remaining_keys, dl_KEYS);
if (KeyLocations_WILL_RANDOMIZE)
{
    ds_list_shuffle(dl_remaining_keys);
}
dl_ItemPool_A = ds_list_create();
ds_list_add(dl_ItemPool_A, "_CANDLE");
ds_list_add(dl_ItemPool_A, "_GLOVE");
ds_list_add(dl_ItemPool_A, "_RAFT");
ds_list_add(dl_ItemPool_A, "_BOOTS");
ds_list_add(dl_ItemPool_A, "_FLUTE");
ds_list_add(dl_ItemPool_A, "_CROSS");
ds_list_add(dl_ItemPool_A, "_HAMMER");
ds_list_add(dl_ItemPool_A, "_BRACELET");
ds_list_add(dl_ItemPool_A, "_BOOK");
ds_list_add(dl_ItemPool_A, "_RFAIRY");
ds_list_add(dl_ItemPool_A, "_NOTE");
if (!KeyLocations_WILL_RANDOMIZE)
{
    switch (CONTROL_ALLKEY)
    {
        case 0:
            ds_list_add(dl_ItemPool_A, "_ALLKEY");
            break;
        case 1:
            if (_ALLKEY_RANDOM_VALUE < 2)
            {
                ds_list_add(dl_ItemPool_A, "_ALLKEY");
            }
            break;
    }
}
var _item_id = "_TROPHY";
ds_map_set(dm_spell_quest, _item_id + "_Town" + "_Name", "_Ruto");
ds_list_add(dl_ItemPool_A, _item_id);
_item_id = "_MIRROR";
ds_map_set(dm_spell_quest, _item_id + "_Town" + "_Name", "_Saria");
ds_list_add(dl_ItemPool_A, _item_id);
_item_id = "_FLOWER";
ds_map_set(dm_spell_quest, _item_id + "_Town" + "_Name", "_Mido");
ds_list_add(dl_ItemPool_A, _item_id);
_item_id = "_CHILD";
ds_map_set(dm_spell_quest, _item_id + "_Town" + "_Name", "_Darunia");
ds_list_add(dl_ItemPool_A, _item_id);
if (QUEST_NUM == 2)
{
    _item_id = "_MASK";
    ds_map_set(dm_spell_quest, _item_id + "_Town" + "_Name", "_Bulblin");
    ds_list_add(dl_ItemPool_A, _item_id);
}
dl_ItemPool_B = ds_list_create();
ds_list_add(dl_ItemPool_B, "_MEAT");
ds_list_add(dl_ItemPool_B, "_SHIELD");
ds_list_add(dl_ItemPool_B, "_RING");
ds_list_add(dl_ItemPool_B, "_PENDANT");
ds_list_add(dl_ItemPool_B, "_SWORD");
ds_list_add(dl_ItemPool_B, "_MAP1");
ds_list_add(dl_ItemPool_B, "_MAP2");
if (QUEST_NUM == 2 && INCLUDE_BOTTLE_LOCATION)
{
    ds_list_add(dl_ItemPool_B, "_BOTTLE");
}
_a = 1;
ds_list_add(dl_ItemPool_B, "_1UP" + hex_str(_a++));
ds_list_add(dl_ItemPool_B, "_1UP" + hex_str(_a++));
ds_list_add(dl_ItemPool_B, "_1UP" + hex_str(_a++));
if (QUEST_NUM == 1)
{
    ds_list_add(dl_ItemPool_B, "_1UP" + hex_str(_a++));
}
_i = f.CONT_MIN_HP + 1;
while (_i <= f.CONT_MAX_HP)
{
    for (var _j = 1; _j <= f.CONT_PIECE_PER_HP; _j++)
    {
        ds_list_add(dl_ItemPool_B, "_HEART" + hex_str(_i) + hex_str(_j));
    }
    _i++;
}
_i = f.CONT_MIN_MP + 1;
while (_i <= f.CONT_MAX_MP)
{
    for (var _j = 1; _j <= f.CONT_PIECE_PER_MP; _j++)
    {
        ds_list_add(dl_ItemPool_B, "_MAGIC" + hex_str(_i) + hex_str(_j));
    }
    _i++;
}
if (ItemLocations_INCLUDE_PBAG)
{
    _count = ds_list_size(dl_PBAGS);
    for (_i = 0; _i < _count; _i++)
    {
        ds_list_add(dl_ItemPool_B, ds_list_find_value(dl_PBAGS, _i));
    }
}
dl_ItemPool_C = ds_list_create();
ds_list_copy(dl_ItemPool_C, dl_ItemPool_B);
ds_list_shuffle(dl_ItemPool_C);
ds_list_copy(dl_prog1, dl_ItemPool_A);
ds_list_shuffle(dl_prog1);
if (CONTROL_ALLKEY == 1 && !KeyLocations_WILL_RANDOMIZE && ds_list_find_index(dl_ItemPool_A, "_ALLKEY") == -1)
{
    if (_ALLKEY_RANDOM_VALUE < 8)
    {
        ds_list_add(dl_ItemPool_A, "_ALLKEY");
        _count = ds_list_size(dl_prog1);
        var _count1 = _count div 3;
        var _idx = _count - 2;
        _idx -= _count1;
        _idx = irandom_range(_idx, _idx + _count1);
        ds_list_insert(dl_prog1, _idx, "_ALLKEY");
    }
}
SafeLocation_LOC_NUM = -1;
ds_list_clear(dl_locations_remaining);
_i = ds_list_size(dl_item_location_NUMS) - 1;
while (_i >= 0)
{
    var _loc_num = ds_list_find_value(dl_item_location_NUMS, _i);
    if (_loc_num != SafeLocation_LOC_NUM)
    {
        if (!KeyLocations_WILL_RANDOMIZE || _loc_num != val(ds_map_find_value(dm_LOCATIONS, "_ALLKEY_Location_Num")))
        {
            ds_list_add(dl_locations_remaining, _loc_num);
        }
    }
    _i--;
}
if (ItemLocations_INCLUDE_PBAG)
{
    _i = ds_list_size(dl_pbag_location_NUMS) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(dl_pbag_location_NUMS, _i);
        if (_loc_num != SafeLocation_LOC_NUM)
        {
            ds_list_add(dl_locations_remaining, _loc_num);
        }
        _i--;
    }
}
if (KeyLocations_WILL_RANDOMIZE)
{
    _i = ds_list_size(dl_key_location_NUMS) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(dl_key_location_NUMS, _i);
        if (_loc_num != FallingKey_LOC_NUM && _loc_num != SafeLocation_LOC_NUM)
        {
            ds_list_add(dl_locations_remaining, _loc_num);
        }
        _i--;
    }
}
ds_list_shuffle(dl_locations_remaining);
if (DEBUG)
{
    repeat (2)
    {
        sdm("");
        ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
    }
    debug_str = "--- ITEM LOCATION RANDO ---";
    sdm(debug_str);
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
    debug_str = "Remaining Locations COUNT $" + hex_str(ds_list_size(dl_locations_remaining));
    debug_str += (", Remaining Items COUNT $" + hex_str(ds_list_size(dl_prog1) + ds_list_size(dl_ItemPool_C)));
    debug_str += (", Remaining Keys COUNT $" + hex_str(ds_list_size(dl_remaining_keys)));
    repeat (1)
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
if (!ds_list_size(dl_locations_remaining))
{
    exit;
}
Rando_randomize_items_1();
ds_map_set(dm_save_data, "_WestA_40_FileName_Quest" + hex_str(QUEST_NUM), "WestA_002");
random_set_seed(Rando_SEED);
if (DEBUG)
{
    sdm("");
    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
}
var _pbag_price_min = 0;
var _pbag_price_max = 0;
var _total = 0;
var _item_id2 = undefined;
var _version = 1;
var _objver1 = undefined;
var _datakey = undefined;
var _item_type = undefined;
var _location_num_ = 0;
var _count = val(ds_map_find_value(dm_LOCATIONS, "_Total_Location_Count"));
for (_i = 1; _i <= _count; _i++)
{
    _location_num_ = hex_str(_i);
    _item_type = ds_map_find_value(dm_LOCATIONS, _location_num_ + "_Item" + "_Type");
    if (!is_undefined(_item_type))
    {
        if (_item_type == "_MAP1" || _item_type == "_MAP2")
        {
            _item_id = ds_map_find_value(dm_save_data, "_Location" + _location_num_ + "_Item" + "_ID" + "_Randomized");
            if (!is_undefined(_item_id))
            {
                var _TYPE = 1;
                if (string_pos("_PBAG", _item_id))
                {
                    _TYPE = 2;
                }
                else if (string_pos("_HEART", _item_id))
                {
                    _TYPE = 3;
                }
                else if (string_pos("_MAGIC", _item_id))
                {
                    _TYPE = 3;
                }
                else if (string_pos("_1UP", _item_id))
                {
                    _TYPE = 3;
                }
                switch (_TYPE)
                {
                    default:
                        _max = 2000;
                        _min = 300;
                        if (TownLocations_WILL_RANDOMIZE)
                        {
                            if (val(ds_map_find_value(dm_save_data, "_Town_Rando_RauruB")) == "_Nabooru" || val(ds_map_find_value(dm_save_data, "_Town_Rando_RauruB")) == "_New_Kasuto" || val(ds_map_find_value(dm_save_data, "_Town_Rando_RutoB")) == "_Nabooru" || val(ds_map_find_value(dm_save_data, "_Town_Rando_RutoB")) == "_New_Kasuto")
                            {
                                if (string_pos("_KEY", _item_id) || ds_list_find_index(dl_ItemPool_A, _item_id) != -1)
                                {
                                    _max = 800;
                                }
                            }
                        }
                        break;
                    case 2:
                        if (!_pbag_price_max)
                        {
                            var _count2 = 0;
                            var _count1 = ds_list_size(dl_PBAGS);
                            for (var _j = 0; _j < _count1; _j++)
                            {
                                _item_id2 = string(ds_list_find_value(dl_PBAGS, _j));
                                _version = val(ds_map_find_value(g.dm_spawn, _item_id2 + "_Version"));
                                _objver1 = object_get_name(ItmE0) + hex_str(_version);
                                var _idx = val(ds_map_find_value(g.dm_go_prop, _objver1 + "_XP"), -1);
                                if (_idx + 1)
                                {
                                    var _val2 = ds_list_find_value(g.dl_XP, _idx);
                                    if (XP_WILL_RANDOMIZE)
                                    {
                                        _val2 = val(ds_map_find_value(dm_save_data, "_XP" + hex_str(_idx)), _val2);
                                    }
                                    if (_val2)
                                    {
                                        _total += _val2;
                                        _count2++;
                                    }
                                }
                            }
                            if (_total && _total >= _count2)
                            {
                                var _val3 = round(_total / _count2);
                                if (_val3)
                                {
                                    var _val2 = 100;
                                    _val3 = max(_val2 + 50, _val3);
                                    _pbag_price_max = _val3 + _val2;
                                    _pbag_price_min = _val3 - _val2;
                                }
                            }
                        }
                        if (_pbag_price_max)
                        {
                            _max = _pbag_price_max;
                            _min = _pbag_price_min;
                        }
                        else
                        {
                            _max = 550;
                            _min = 350;
                        }
                        break;
                    case 3:
                        _max = 4000;
                        _min = 300;
                        break;
                }
                var _min = max(1, _min);
                var _max = max(_min + 100, _max);
                var _val = irandom(_max - _min) + _min;
                _val = clamp(_val, _min, _max);
                _datakey = "_Map" + string(1 + (_item_type == "_MAP2"));
                ds_map_set(dm_save_data, _datakey + "_Cost", _val);
                if (DEBUG)
                {
                    debug_str = _datakey + ", _min: " + string(_min) + ", _max: " + string(_max) + ", _val: " + string(_val) + ", _item_id: " + _item_id + ", _TYPE: " + string(_TYPE);
                    sdm(debug_str);
                    ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
                }
            }
        }
    }
}
ds_map_destroy(_dm);
_dm = undefined;
ds_list_destroy(dl_remaining_keys);
dl_remaining_keys = undefined;
ds_list_destroy(dl_qualified_locations);
dl_qualified_locations = undefined;
ds_list_destroy(dl_qualified_locations_old);
dl_qualified_locations_old = undefined;
ds_list_destroy(dl_qualified_locations_new);
dl_qualified_locations_new = undefined;
ds_list_destroy(dl_prog1);
dl_prog1 = undefined;
ds_list_destroy(dl_prog2);
dl_prog2 = undefined;
ds_list_destroy(dl_prog_spells);
dl_prog_spells = undefined;
ds_map_destroy(dm_spell_quest);
dm_spell_quest = undefined;
ds_list_destroy(dl_loc_cats);
dl_loc_cats = undefined;
ds_list_destroy(dl_loc_num_options);
dl_loc_num_options = undefined;
