var _arg = 0;
var _BIOME = argument[_arg++];
ds_map_set(dm_enc, _BIOME + "_Has" + "_Encounter" + "_Scene", argument_count > _arg && argument[_arg++]);
ds_map_set(dm_enc, _BIOME + "_Can" + "_Spawn" + "_EncounterInstance", argument_count > _arg && argument[_arg++]);
if (argument_count > _arg)
{
    ds_map_set(dm_enc, _BIOME + "_Spawn" + "_Cooldown", argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_map_set(dm_enc, _BIOME + "_EncounterInstance" + "_Duration", argument[_arg++]);
}
if (argument_count > _arg)
{
    var _CHAR_COUNT = 2;
    var _DATA = argument[_arg++];
    var _COUNT = string_length(_DATA) div _CHAR_COUNT;
    for (var _i = 0; _i < _COUNT; _i++)
    {
        var _val = string_copy(_DATA, (_CHAR_COUNT * _i) + 1, _CHAR_COUNT);
        _val = str_hex(_val);
        ds_map_set(dm_enc, _BIOME + "_Spawn" + "_Chance" + hex_str(_i + 1), _val);
    }
}
