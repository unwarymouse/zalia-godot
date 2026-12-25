if (Door_timer)
{
    Door_timer--;
    if (!Door_timer && Door_state == 2)
    {
        Door_state = 0;
    }
}
switch (sub_state)
{
    case sub_state_IDLE:
        var _switch_is_set = 0;
        var _DIST = 2;
        var _i = ds_grid_width(dg_Switches) - 1;
        while (_i >= 0)
        {
            var _x = ds_grid_get(dg_Switches, _i, 0) + 8;
            var _yb = ds_grid_get(dg_Switches, _i, 1);
            _switch_is_set = 0;
            with (PushA)
            {
                if (moving_dir)
                {
                    continue;
                }
                if ((yb >> 3) == (_yb >> 3) && (x >> 3) == (_x >> 3) && wINw(x, 1, _x - _DIST, _DIST << 1))
                {
                    _switch_is_set = 1;
                    break;
                }
            }
            if (!_switch_is_set)
            {
                break;
            }
            _i--;
        }
        if (_switch_is_set)
        {
            Door_timer = DURATION2;
            Door_state = 2;
            aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
            aud_play_sound(get_audio_theme_track("_EnemyDeath"));
            ds_map_set(f.dm_quests, dk_spawn + "_Complete", 1);
            aud_play_sound(get_audio_theme_track("_Secret"));
            sub_state = sub_state_COMPLETE1;
            exit;
        }
        break;
    case sub_state_COMPLETE1:
        if (Door_timer < DRAW_CUE1)
        {
            var _SOLID = 0;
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
            sub_state = sub_state_DONE;
        }
        break;
    case sub_state_DONE:
        break;
}
