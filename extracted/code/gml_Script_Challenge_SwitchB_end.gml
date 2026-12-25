var _exists = 0;
if (ver == 4)
{
    if (surface_exists(Water_surf1))
    {
        surface_free(Water_surf1);
    }
    var _COUNT0 = val(ds_map_find_value(Water_dm, "_Waterfall_Count"));
    if (_COUNT0)
    {
        for (var _i = 0; _i < _COUNT0; _i++)
        {
            if (!is_undefined(ds_map_find_value(Water_dm, "_Waterfall" + hex_str(_i + 1) + "_Surface")) && surface_exists(ds_map_find_value(Water_dm, "_Waterfall" + hex_str(_i + 1) + "_Surface")))
            {
                surface_free(ds_map_find_value(Water_dm, "_Waterfall" + hex_str(_i + 1) + "_Surface"));
            }
        }
    }
    _exists = variable_instance_exists(id, "Water_dm");
    if (_exists)
    {
        _exists = !is_undefined(Water_dm);
    }
    if (_exists)
    {
        _exists = ds_exists(Water_dm, ds_type_map);
    }
    if (_exists)
    {
        ds_map_destroy(Water_dm);
    }
    if (_exists)
    {
        Water_dm = undefined;
    }
}
