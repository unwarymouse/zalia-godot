switch (sub_state)
{
    case SUB_STATE_CHLG_1A:
        if (global.pc.ogr)
        {
            break;
        }
        var _ROW = global.pc.csBtm1Y >> 3;
        if (wINw(global.pc.csBtm1X, global.pc.csBtm2X - global.pc.csBtm1X, ds_grid_get(dg_platform, 0, 1) << 3, 16) && _ROW == ds_grid_get(dg_platform, 0, 2))
        {
            for (var _i = 0; _i < Platform_COUNT; _i++)
            {
                ds_grid_set(dg_platform, _i, 0, 0);
            }
            PlatformNext_idx = 0;
            ds_grid_set(dg_platform, PlatformNext_idx, 0, 1);
            aud_play_combo1(3);
            sub_state = SUB_STATE_CHLG_1B;
        }
        break;
    case SUB_STATE_CHLG_1B:
        if (global.pc.ogr || !(global.pc.cs & 4))
        {
            break;
        }
        var _ROW = global.pc.csBtm1Y >> 3;
        var _CLM1 = global.pc.csBtm1X >> 3;
        var _CLM2 = global.pc.csBtm2X >> 3;
        var _c1 = is_in_grid(_CLM1, _ROW, g.rm_clms, g.rm_rows);
        var _c2 = is_in_grid(_CLM2, _ROW, g.rm_clms, g.rm_rows);
        var _SOLID1 = 0;
        if (_c1)
        {
            _SOLID1 = ds_grid_get(global.dg_solid, _CLM1, _ROW);
        }
        var _SOLID2 = 0;
        if (_c2)
        {
            _SOLID2 = ds_grid_get(global.dg_solid, _CLM2, _ROW);
        }
        if ((!_c1 || !_SOLID1) && (!_c2 || !_SOLID2))
        {
            break;
        }
        if (_SOLID1 & 2 || _SOLID2 & 2)
        {
            var _W = 16;
            var _x = global.pc.x - (_W >> 1);
            var _y = _ROW << 3;
            for (var _i = 1; _i < Platform_COUNT; _i++)
            {
                if (ds_grid_get(dg_platform, _i, 0))
                {
                    continue;
                }
                _c1 = rectInRect(_x, _y, _W, 8, ds_grid_get(dg_platform, _i, 1) << 3, ds_grid_get(dg_platform, _i, 2) << 3, 16, 8);
                _c2 = rectInRect(_x, _y, _W, 8, ds_grid_get(dg_platform, _i - 1, 1) << 3, ds_grid_get(dg_platform, _i - 1, 2) << 3, 16, 8);
                if (_c1 || _c2)
                {
                    if (_c1)
                    {
                        ds_grid_set(dg_platform, _i, 0, 1);
                        if ((_i + 1) == Platform_COUNT)
                        {
                            facing_dir = -1;
                            hspd = (hspd_jump * facing_dir) & 255;
                            vspd = VSPD_REVEAL;
                            ogr = 1;
                            stun_timer = STUN_DURATION1;
                            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                            aud_play_sound(SND_REVEAL);
                            sub_state = SUB_STATE_ACTV;
                        }
                        else
                        {
                            PlatformNext_idx = _i + 1;
                            aud_play_combo1(3);
                        }
                    }
                    exit;
                }
                break;
            }
        }
        for (var _i = 0; _i < Platform_COUNT; _i++)
        {
            ds_grid_set(dg_platform, _i, 0, 0);
        }
        aud_play_combo1(3);
        sub_state = SUB_STATE_CHLG_1A;
        break;
    case SUB_STATE_ACTV:
        Kakusu_update();
        break;
}
