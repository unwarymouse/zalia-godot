var _arg = 0;
var _PLACEMENT_COUNT = argument[_arg++];
var _WILL_ADD_TO_SAVE_DATA = argument[_arg++];
if (KeyLocations_WILL_RANDOMIZE)
{
    if (_PLACEMENT_COUNT)
    {
        for (var _i = 0; _i < _PLACEMENT_COUNT; _i++)
        {
            var _j = ds_list_size(dl_remaining_keys) - 1;
            while (_j >= 0)
            {
                var _item_id = ds_list_find_value(dl_remaining_keys, _j);
                Rando_set_loc_num_options(_item_id);
                if (ds_list_size(dl_loc_num_options))
                {
                    ds_list_shuffle(dl_loc_num_options);
                    var _loc_num = ds_list_find_value(dl_loc_num_options, 0);
                    if (Rando_set_data_1a(_loc_num, _item_id))
                    {
                        var _idx = ds_list_find_index(dl_remaining_keys, _item_id);
                        if (_idx != -1)
                        {
                            ds_list_delete(dl_remaining_keys, _idx);
                        }
                        _idx = ds_list_find_index(dl_locations_remaining, _loc_num);
                        if (_idx != -1)
                        {
                            ds_list_delete(dl_locations_remaining, _idx);
                        }
                        if (!ds_list_size(dl_remaining_keys) || !ds_list_size(dl_locations_remaining))
                        {
                            _i = _PLACEMENT_COUNT;
                        }
                        break;
                    }
                }
                _j--;
            }
        }
    }
}
else
{
    var _COUNT = ds_list_size(dl_KEYS);
    for (var _i = 0; _i < _COUNT; _i++)
    {
        if (ds_list_size(dl_keys_placed) >= _COUNT)
        {
            break;
        }
        var _item_id = ds_list_find_value(dl_KEYS, _i);
        if (ds_list_find_index(dl_keys_placed, _item_id) == -1 && ds_list_find_index(dl_remaining_keys, _item_id) != -1)
        {
            var _loc_num = val(ds_map_find_value(dm_LOCATIONS, _item_id + "_Location" + "_Num"));
            var _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"), "undefined");
            if (Rando_is_qual_location(_loc_id, _item_id))
            {
                if (_WILL_ADD_TO_SAVE_DATA)
                {
                    if (Rando_set_data_1a(_loc_num, _item_id))
                    {
                        var _idx = ds_list_find_index(dl_remaining_keys, _item_id);
                        if (_idx != -1)
                        {
                            ds_list_delete(dl_remaining_keys, _idx);
                        }
                        if (_item_id == FallingKey_ITEM_ID)
                        {
                            FallingKey_item_placed = 1;
                        }
                    }
                }
                else
                {
                    ds_list_add(dl_keys_placed, _item_id);
                }
            }
        }
    }
}
