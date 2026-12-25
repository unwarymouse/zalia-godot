var _COUNT = ds_list_size(dl_SPELLS);
for (var _i = 0; _i < _COUNT; _i++)
{
    if (ds_list_size(dl_spells_placed) >= _COUNT)
    {
        break;
    }
    var _spell_id = ds_list_find_value(dl_SPELLS, _i);
    if (ds_list_find_index(dl_spells_placed, _spell_id) == -1)
    {
        var _loc_num = val(ds_map_find_value(dm_save_data, _spell_id + "_Location" + "_Num"));
        var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"), "undefined");
        var _loc_id = _rm_name + "_Spell";
        if (Rando_is_qual_location(_loc_id))
        {
            Rando_set_data_1a(_loc_num, _spell_id);
        }
    }
}
