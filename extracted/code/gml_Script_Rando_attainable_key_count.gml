var _i = 0;
var _DUNGEON_NUM_ = hex_str(argument[_i++]);
var _count = 0;
var _num = 1;
repeat (val(ds_map_find_value(g.dm_spawn, "_Dungeon" + _DUNGEON_NUM_ + "_Key" + "_Count")))
{
    if (Rando_is_attainable("_KEY" + _DUNGEON_NUM_ + hex_str(_num++)))
    {
        _count++;
    }
}
return _count;
