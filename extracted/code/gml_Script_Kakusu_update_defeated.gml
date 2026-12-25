if (state == state_EXPLODE && !is_undefined(dk_spawn) && is_undefined(ds_map_find_value(f.dm_kakusu, dk_spawn)))
{
    f.kakusu_count = val(ds_map_find_value(f.dm_kakusu, "_Defeated_Count")) + 1;
    ds_map_set(f.dm_kakusu, "_Defeated_Count", f.kakusu_count);
    ds_map_set(f.dm_kakusu, dk_spawn, 1);
    var _TYPE = 2;
    _TYPE -= (body_type == 1);
    _TYPE -= (body_type == 1 && eyes_type == 1);
    ds_map_set(f.dm_kakusu, hex_str(f.kakusu_count) + "_Sprite" + "_Type", _TYPE);
}
