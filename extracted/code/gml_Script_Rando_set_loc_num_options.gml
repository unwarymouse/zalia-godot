var _ITEM_ID = argument[0];
var _METHOD = 2;
if (argument_count > 1)
{
    _METHOD = argument[1];
}
_METHOD = clamp(_METHOD, 1, 2);
var _GIVE_NEW_LOC_HIGHER_CHANCE = ds_list_find_index(dl_ItemPool_A, _ITEM_ID) != -1;
ds_list_clear(dl_qualified_locations);
ds_list_clear(dl_loc_cats);
ds_list_clear(dl_loc_num_options);
var _i = ds_list_size(dl_locations_remaining) - 1;
while (_i >= 0)
{
    var _loc_num = ds_list_find_value(dl_locations_remaining, _i);
    var _loc_id = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Location" + "_ID"));
    if (Rando_is_qual_location(string(_loc_id), _ITEM_ID))
    {
        ds_list_add(dl_qualified_locations, _loc_num);
        switch (_METHOD)
        {
            case 1:
                ds_list_add(dl_loc_num_options, _loc_num);
                break;
            case 2:
                var _loc_cat = ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Category");
                var _val = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Obscure"), -1);
                if (!isVal(_val, 2, 3))
                {
                    if (!is_undefined(_loc_cat) && ds_list_find_index(dl_loc_cats, _loc_cat) == -1)
                    {
                        ds_list_add(dl_loc_cats, _loc_cat);
                        ds_list_add(dl_loc_num_options, _loc_num);
                    }
                }
                break;
        }
    }
    _i--;
}
if (_METHOD == 2)
{
    _i = ds_list_size(dl_qualified_locations) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(dl_qualified_locations, _i);
        var _loc_cat = ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Category");
        var _val = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Obscure"), -1);
        if (isVal(_val, 2, 3))
        {
            _val = "_Obscure" + hex_str(_val);
            if (!is_undefined(_loc_cat) && ds_list_find_index(dl_loc_cats, _loc_cat) == -1 && ds_list_find_index(dl_loc_cats, _val) == -1 && ds_list_find_index(dl_loc_num_options, _loc_num) == -1)
            {
                ds_list_add(dl_loc_cats, _val);
                ds_list_add(dl_loc_num_options, _loc_num);
            }
        }
        _i--;
    }
}
ds_list_clear(dl_qualified_locations_new);
if (ds_list_size(dl_qualified_locations) > ds_list_size(dl_qualified_locations_old))
{
    _i = ds_list_size(dl_qualified_locations) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(dl_qualified_locations, _i);
        if (ds_list_find_index(dl_qualified_locations_old, _loc_num) == -1)
        {
            ds_list_add(dl_qualified_locations_new, _loc_num);
        }
        _i--;
    }
}
if (ds_list_size(dl_loc_num_options))
{
    var _dl_OPTIONS = ds_list_create();
    ds_list_copy(_dl_OPTIONS, dl_loc_num_options);
    ds_list_clear(dl_loc_num_options);
    _i = ds_list_size(_dl_OPTIONS) - 1;
    while (_i >= 0)
    {
        var _loc_num = ds_list_find_value(_dl_OPTIONS, _i);
        var _val = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Obscure"), -1);
        var _count = 1;
        if (ItemLocations_LIMIT_OBSCURE)
        {
            switch (_val)
            {
                default:
                    _count = 10 + (_GIVE_NEW_LOC_HIGHER_CHANCE && ds_list_find_index(dl_qualified_locations_new, _loc_num) != -1);
                    break;
                case 2:
                    _count = 3;
                    break;
                case 3:
                    _count = 1;
                    break;
            }
        }
        else if (_GIVE_NEW_LOC_HIGHER_CHANCE)
        {
            _count = 10 + (ds_list_find_index(dl_qualified_locations_new, _loc_num) != -1);
        }
        repeat (_count)
        {
            ds_list_add(dl_loc_num_options, _loc_num);
        }
        _i--;
    }
    ds_list_destroy(_dl_OPTIONS);
    _dl_OPTIONS = undefined;
}
