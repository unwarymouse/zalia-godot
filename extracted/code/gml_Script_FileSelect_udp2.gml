ds_map_set(SaveFileRandoInfo_dm, "_Need_Surface", 0);
for (var _i = 0; _i < 3; _i++)
{
    var _datakey0 = "_Save_File" + hex_str(_i + 1);
    ds_map_set(SaveFileRandoInfo_dm, _datakey0 + "_Need" + "_Surface", 0);
    if (!is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Rando" + "_Settings")))
    {
        if (is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")) || !surface_exists(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")))
        {
            ds_map_set(SaveFileRandoInfo_dm, "_Need_Surface", 1);
            ds_map_set(SaveFileRandoInfo_dm, _datakey0 + "_Need" + "_Surface", 1);
        }
    }
}
