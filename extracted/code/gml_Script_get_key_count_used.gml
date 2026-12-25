var _arg = 0;
var _DUNGEON_NUM = argument[_arg++];
if (_DUNGEON_NUM < 1 || _DUNGEON_NUM > 6)
{
    return 0;
}
var _count = 0;
var _COUNT = val(ds_map_find_value(g.dm_spawn, "_Dungeon" + hex_str(_DUNGEON_NUM) + "_Key" + "_Count"));
for (var _i = 1; _i <= _COUNT; _i++)
{
    var _key_id = "_KEY" + hex_str(_DUNGEON_NUM) + hex_str(_i);
    if (val(ds_map_find_value(f.dm_keys, _key_id + "_Acquired")) && val(ds_map_find_value(f.dm_keys, _key_id + "_Used")))
    {
        _count++;
    }
}
return _count;
