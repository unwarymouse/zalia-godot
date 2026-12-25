if (!Rando_is_attainable("_STABDOWN", "_GLOVE") || !Rando_is_attainable("_JUMP"))
{
    return 0;
}
var _REQUIRED_COUNT = 12;
var _count = 0;
if (Rando_is_attainable("_JUMP"))
{
    _count++;
}
if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Parapa_PalaceA"), "_Parapa_Palace")) && Rando_is_attainable("_CANDLE", "_FIRE"))
{
    _count++;
}
if (Rando_can_reach_Z1Area())
{
    _count++;
}
if (Rando_can_reach_RoyalCemetery() && Rando_is_attainable("_JUMP", "_FAIRY"))
{
    _count++;
}
if (Rando_can_reach_RutoMtnRuins() && Rando_is_attainable("_JUMP") && Rando_is_attainable("_STABDOWN"))
{
    _count++;
}
if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Island_PalaceA"), "_Island_Palace")) && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_STABDOWN"))
{
    _count++;
}
if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Town_Rando_DaruniaA"), "_Darunia")) && Rando_can_traverse_Darunia_town() && Rando_is_attainable("_STABDOWN") && Rando_is_attainable("_STABUP") && Rando_is_attainable("_GLOVE") && Rando_is_attainable("_JUMP"))
{
    _count++;
}
if (Rando_can_reach_DaruniaField())
{
    _count++;
}
if (Rando_can_reach_MazeIsl() && Rando_is_attainable("_FAIRY"))
{
    _count++;
}
if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Three_Eye_Rock_PalaceA"), "_Three_Eye_Rock_Palace")))
{
    if (Rando_is_attainable("_ALLKEY") || Rando_attainable_key_count(val(ds_map_find_value(g.dm_dungeon, "_Dungeon_Num_Three_Eye_Rock_Palace"), 6)) >= 6)
    {
        if (Rando_are_attainable("_FAIRY", "_JUMP") && Rando_is_attainable("_STABDOWN") && Rando_is_attainable("_GLOVE"))
        {
            _count++;
        }
    }
}
if (Rando_can_reach_KasutoArea() && Rando_is_attainable("_CROSS") && Rando_is_attainable("_BOOK"))
{
    var _dk = "_Spell_Sequence03";
    var _spell_seq = ds_map_find_value(f.dm_quests, _dk);
    if (!is_undefined(_spell_seq))
    {
        _count++;
        _spell_seq = val(ds_map_find_value(dm_save_data, _dk), _spell_seq);
        var _COUNT = string_length(_spell_seq) >> 1;
        for (var _i = 0; _i < _COUNT; _i++)
        {
            var _spell_name = string_copy(_spell_seq, (_i << 1) + 1, 2);
            _spell_name = ds_map_find_value(g.dm_Spell, _spell_name + "_Name");
            if (is_undefined(_spell_name) || !Rando_is_attainable(_spell_name))
            {
                _count--;
                break;
            }
        }
    }
}
if (Rando_is_attainable("_RAFT") && Rando_can_traverse_NIslMtnPass() && Rando_is_attainable("_THUNDER"))
{
    _count++;
}
return _count >= _REQUIRED_COUNT;
