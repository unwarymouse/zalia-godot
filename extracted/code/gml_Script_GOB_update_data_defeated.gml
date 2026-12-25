with (argument0)
{
    var _DK = get_defeated_dk();
    var _dk = _DK + object_get_name(object_index) + "_Version" + hex_str(ver);
    ds_map_set(f.dm_quests, _dk, val(ds_map_find_value(f.dm_quests, _dk)) + 1);
    _dk += g.rm_name;
    ds_map_set(f.dm_quests, _dk, val(ds_map_find_value(f.dm_quests, _dk)) + 1);
    if (is_undefined(dk_spawn))
    {
        exit;
    }
    _dk += ("_Spawn_Idx" + string_copy(dk_spawn, string_length(dk_spawn) - 2, 2));
    ds_map_set(f.dm_quests, _dk, val(ds_map_find_value(f.dm_quests, _dk)) + 1);
    _dk = _DK + dk_spawn;
    ds_map_set(f.dm_quests, _dk, val(ds_map_find_value(f.dm_quests, _dk)) + 1);
}
