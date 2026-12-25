with (global.OVERWORLD)
{
    var _TSRC = ds_grid_get(dg_tsrc, (pcrc >> 0) & 255, (pcrc >> 8) & 255);
    var _BIOME = ds_map_find_value(Biome_dm, "_TSRC" + hex_str(_TSRC) + "_Biome");
    if (!is_undefined(_BIOME) && !is_undefined(ds_map_find_value(Biome_dm, _BIOME + "_Biome" + "_Num")) && !val(ds_map_find_value(dm_enc, _BIOME + "_Can" + "_Spawn" + "_EncounterInstance")))
    {
        return 1;
    }
}
return 0;
