var _arg = 0;
var _WILL_ADD_TO_SAVE_DATA = argument[_arg++];
var _COUNT = ds_list_size(dl_KEYS);
for (var _i = 0; _i < _COUNT; _i++)
{
    if (ds_list_size(dl_keys_placed) >= _COUNT)
    {
        break;
    }
    var _item_id = ds_list_find_value(dl_KEYS, _i);
    if (ds_list_find_index(dl_keys_placed, _item_id) == -1)
    {
        var _loc_num = val(ds_map_find_value(dm_LOCATIONS, _item_id + "_Location" + "_Num"));
        var _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"), "undefined");
        if (Rando_is_qual_location(_loc_id, _item_id))
        {
            if (_WILL_ADD_TO_SAVE_DATA)
            {
                var _WAS_PLACED = Rando_set_data_1a(_loc_num, _item_id);
                if (_WAS_PLACED)
                {
                }
            }
            else
            {
                ds_list_add(dl_keys_placed, _item_id);
            }
        }
    }
}
