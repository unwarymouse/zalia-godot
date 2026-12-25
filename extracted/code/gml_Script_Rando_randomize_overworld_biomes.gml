global.can_rando_ow_tsrc = OverworldBiomes_WILL_RANDOMIZE;
save_game_pref();
random_set_seed(Rando_SEED);
var _dm_RANDO_OW_TSRC = ds_map_create();
var _dl_RANDO_BIOME_A = ds_list_create();
var _dl_RANDO_BIOME_B = ds_list_create();
var _dk1 = "_Rando_Biome";
with (global.OVERWORLD)
{
    var _COUNT1 = val(ds_map_find_value(Biome_dm, "_Biome_Count"));
    for (_i = 1; _i <= _COUNT1; _i++)
    {
        var _val1 = val(ds_map_find_value(Biome_dm, "_Biome" + hex_str(_i)));
        if (val(ds_map_find_value(dm_enc, _dk1 + string(_val1))))
        {
            ds_list_add(_dl_RANDO_BIOME_A, _val1);
        }
    }
    ds_list_copy(_dl_RANDO_BIOME_B, _dl_RANDO_BIOME_A);
    ds_list_shuffle(_dl_RANDO_BIOME_B);
    var _i = ds_list_size(_dl_RANDO_BIOME_A) - 1;
    while (_i >= 0)
    {
        var _val1 = ds_list_find_value(_dl_RANDO_BIOME_A, _i);
        var _val2 = ds_list_find_value(_dl_RANDO_BIOME_B, _i);
        var _val4 = ds_map_find_value(dm_enc, _dk1 + _val2 + "_TSRC" + "_Primary");
        if (!is_undefined(_val4))
        {
            var _val3 = ds_map_find_value(dm_enc, _dk1 + _val1 + "_TSRC" + "_Primary");
            if (!is_undefined(_val3))
            {
                ds_map_set(_dm_RANDO_OW_TSRC, hex_str(_val3), val(ds_map_find_value(dm_enc, _dk1 + _val2 + "_TSRC" + "_Primary"), _val4));
            }
            _val3 = ds_map_find_value(dm_enc, _dk1 + _val1 + "_TSRC" + "_Secondary");
            if (!is_undefined(_val3))
            {
                ds_map_set(_dm_RANDO_OW_TSRC, hex_str(_val3), val(ds_map_find_value(dm_enc, _dk1 + _val2 + "_TSRC" + "_Secondary"), _val4));
            }
            _val3 = ds_map_find_value(dm_enc, _dk1 + _val1 + "_TSRC" + "_Tertiary");
            if (!is_undefined(_val3))
            {
                ds_map_set(_dm_RANDO_OW_TSRC, hex_str(_val3), val(ds_map_find_value(dm_enc, _dk1 + _val2 + "_TSRC" + "_Tertiary"), _val4));
            }
            _val3 = ds_map_find_value(dm_enc, _dk1 + _val1 + "_TSRC" + "_Special");
            if (!is_undefined(_val3))
            {
                ds_map_set(_dm_RANDO_OW_TSRC, hex_str(_val3), val(ds_map_find_value(dm_enc, _dk1 + _val2 + "_TSRC" + "_Special"), _val4));
            }
        }
        _i--;
    }
}
var _val = json_encode(_dm_RANDO_OW_TSRC);
ds_map_set(dm_save_data, "_Overworld_TSRC_Randomized", _val);
ds_map_destroy(_dm_RANDO_OW_TSRC);
_dm_RANDO_OW_TSRC = undefined;
ds_list_destroy(_dl_RANDO_BIOME_A);
_dl_RANDO_BIOME_A = undefined;
ds_list_destroy(_dl_RANDO_BIOME_B);
_dl_RANDO_BIOME_B = undefined;
