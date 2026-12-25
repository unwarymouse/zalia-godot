var _complete = 0;
if (!is_undefined(dk_spawn))
{
    _complete = !!val(ds_map_find_value(f.dm_quests, dk_spawn + "_Complete"));
}
if (_complete)
{
    Door_state = 0;
    sub_state = sub_state_DONE;
}
else
{
    Door_state = 1;
    var _SOLID = 1;
    var _clm1 = Door_XL >> 3;
    var _row1 = Door_YT >> 3;
    for (var _i = 0; _i < Door_Blocks_COUNT; _i++)
    {
        var _clm2 = _clm1;
        var _row2 = _row1 + (_i << 1);
        tile_change_1a(0, (_clm2 + 0) << 3, (_row2 + 0) << 3, -1, 0, _SOLID);
        tile_change_1a(0, (_clm2 + 1) << 3, (_row2 + 0) << 3, -1, 0, _SOLID);
        tile_change_1a(0, (_clm2 + 0) << 3, (_row2 + 1) << 3, -1, 0, _SOLID);
        tile_change_1a(0, (_clm2 + 1) << 3, (_row2 + 1) << 3, -1, 0, _SOLID);
    }
}
