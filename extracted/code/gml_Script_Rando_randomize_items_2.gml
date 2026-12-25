var _COUNT_HP = argument[0];
var _COUNT_MP = argument[1];
var _dl_remaining_items = ds_list_create();
ds_list_copy(_dl_remaining_items, dl_ItemPool_C);
for (var _i = 0; _i < 2; _i++)
{
    var _count, _type;
    if (_i)
    {
        _type = "_MAGIC";
        _count = _COUNT_MP;
    }
    else
    {
        _type = "_HEART";
        _count = _COUNT_HP;
    }
    for (var _j = 0; _j < _count; _j++)
    {
        if (!ds_list_size(dl_locations_remaining) || !ds_list_size(dl_ItemPool_C))
        {
            _i = 2;
            break;
        }
        ds_list_copy(_dl_remaining_items, dl_ItemPool_C);
        var _k = ds_list_size(_dl_remaining_items) - 1;
        while (_k >= 0)
        {
            var _item_id = ds_list_find_value(_dl_remaining_items, _k);
            if (string_pos(_type, _item_id))
            {
                ds_list_clear(dl_loc_num_options);
                var _m = ds_list_size(dl_locations_remaining) - 1;
                while (_m >= 0)
                {
                    var _loc_num = ds_list_find_value(dl_locations_remaining, _m);
                    var _loc_id = ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID");
                    var _val = ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Category");
                    if (!is_undefined(_loc_id) && !is_undefined(_val))
                    {
                        var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"), "undefined");
                        var _qual = 0;
                        if (isVal(_val, LocCatID_West01, LocCatID_West02))
                        {
                            _qual = 1;
                        }
                        else if (_val == LocCatID_Town01)
                        {
                            var _town_name = ds_map_find_value(g.dm_rm, _rm_name + "_Town" + "_Name");
                            if (!is_undefined(_town_name))
                            {
                                if (TownLocations_WILL_RANDOMIZE)
                                {
                                    _town_name = val(ds_map_find_value(dm_save_data, "_Town_Rando" + _town_name + "A"), _town_name);
                                }
                                _qual = isVal(_town_name, "_Rauru", "_Ruto", "_Saria");
                            }
                        }
                        else if (_val == LocCatID_Dngn01)
                        {
                            var _dungeon_name = ds_map_find_value(g.dm_rm, _rm_name + "_Dungeon" + "_Name");
                            if (!is_undefined(_dungeon_name))
                            {
                                if (DungeonLocations_WILL_RANDOMIZE)
                                {
                                    _dungeon_name = val(ds_map_find_value(dm_save_data, "_Dungeon_Rando" + _dungeon_name + "A"), _dungeon_name);
                                }
                                _qual = isVal(_dungeon_name, "_Parapa_Palace", "_Midoro_Palace");
                            }
                        }
                        if (_qual)
                        {
                            _qual = Rando_is_qual_location(string(_loc_id), _item_id);
                        }
                        if (_qual)
                        {
                            ds_list_add(dl_loc_num_options, _loc_num);
                        }
                    }
                    _m--;
                }
                if (ds_list_size(dl_loc_num_options))
                {
                    ds_list_shuffle(dl_loc_num_options);
                    var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
                    if (Rando_set_data_1a(_loc_num, _item_id))
                    {
                        var _idx = ds_list_find_index(dl_ItemPool_C, _item_id);
                        if (_idx != -1)
                        {
                            ds_list_delete(dl_ItemPool_C, _idx);
                        }
                        _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                        if (_idx != -1)
                        {
                            ds_list_delete(dl_locations_remaining, _idx);
                        }
                        if (DEBUG)
                        {
                            var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"), "undefined");
                            var _item_num = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Location" + "_Num"));
                            var _loc_id = _rm_name + hex_str(_item_num);
                            if (!Rando_is_qual_location(_loc_id, _item_id))
                            {
                                sdm("Rando_is_qual_location() THINKS YOU CANT GET TO:  " + _loc_id + " FOR ITEM " + _item_id);
                            }
                        }
                        break;
                    }
                }
            }
            _k--;
        }
    }
}
ds_list_destroy(_dl_remaining_items);
_dl_remaining_items = undefined;
