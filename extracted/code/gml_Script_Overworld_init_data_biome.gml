var _arg = 0;
var _BIOME = argument[_arg++];
var _TSRC_DATA = argument[_arg++];
ds_map_set(Biome_dm, "_Biome_Count", val(ds_map_find_value(Biome_dm, "_Biome_Count")) + 1);
var _BIOME_NUM = ds_map_find_value(Biome_dm, "_Biome_Count");
ds_map_set(Biome_dm, "_Biome" + hex_str(_BIOME_NUM), _BIOME);
ds_map_set(Biome_dm, _BIOME + "_Biome" + "_Num", _BIOME_NUM);
var _i = (string_length(_TSRC_DATA) >> 2) - 1;
while (_i >= 0)
{
    var _tsrc_ = string_copy(_TSRC_DATA, (_i << 2) + 1, 4);
    ds_map_set(Biome_dm, "_TSRC" + _tsrc_ + "_Biome", _BIOME);
    _i--;
}
var _dk = "_Rando_Biome" + _BIOME;
var _IS_RANDO_BIOME = 0;
if (argument_count > _arg)
{
    _IS_RANDO_BIOME = argument[_arg++];
}
ds_map_set(dm_enc, _dk, _IS_RANDO_BIOME);
if (argument_count > _arg && argument[_arg++] >= 0)
{
    ds_map_set(dm_enc, _dk + "_TSRC" + "_Special", argument[_arg - 1]);
}
if (argument_count > _arg && argument[_arg++] >= 0)
{
    ds_map_set(dm_enc, _dk + "_TSRC" + "_Primary", argument[_arg - 1]);
}
if (argument_count > _arg && argument[_arg++] >= 0)
{
    ds_map_set(dm_enc, _dk + "_TSRC" + "_Secondary", argument[_arg - 1]);
}
if (argument_count > _arg && argument[_arg++] >= 0)
{
    ds_map_set(dm_enc, _dk + "_TSRC" + "_Tertiary", argument[_arg - 1]);
}
return _BIOME;
