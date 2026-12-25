var _COUNT = ds_list_size(dl_SKILLS);
for (var _i = 0; _i < _COUNT; _i++)
{
    if (ds_list_size(dl_skills_placed) >= _COUNT)
    {
        break;
    }
    var _skill = ds_list_find_value(dl_SKILLS, _i);
    if (ds_list_find_index(dl_skills_placed, _skill) == -1 && Rando_is_qual_location(_skill))
    {
        ds_list_add(dl_skills_placed, _skill);
        if (DEBUG)
        {
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
            debug_str = "SKILL  '" + _skill + "'  PLACED!";
            sdm(debug_str);
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), debug_str);
            sdm("");
            ds_map_set(dm_debug_data, "_Data01" + hex_str(++debug_data_count), "");
        }
    }
}
