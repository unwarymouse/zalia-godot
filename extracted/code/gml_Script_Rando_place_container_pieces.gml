var _HEART_COUNT = argument0;
var _MAGIC_COUNT = argument1;
var _dl_remaining_items = ds_list_create();
for (var _i = 0; _i < 2; _i++)
{
    var _count, _type;
    if (_i)
    {
        _type = "_MAGIC";
        _count = _MAGIC_COUNT;
    }
    else
    {
        _type = "_HEART";
        _count = _HEART_COUNT;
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
                Rando_set_loc_num_options(_item_id, 1);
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
