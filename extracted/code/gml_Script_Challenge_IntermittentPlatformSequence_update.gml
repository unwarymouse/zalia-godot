var _i = ds_grid_width(dg_restart) - 1;
while (_i >= 0)
{
    var _x = ds_grid_get(dg_restart, _i, 1);
    var _y = ds_grid_get(dg_restart, _i, 2);
    var _w = ds_grid_get(dg_restart, _i, 3);
    var _h = ds_grid_get(dg_restart, _i, 4);
    if (rectInRect(_x, _y, _w, _h, global.pc.BodyHB_xl, global.pc.BodyHB_yt, global.pc.BodyHB_w, global.pc.BodyHB_h) && seq_dir != ds_grid_get(dg_restart, _i, 0))
    {
        var _ready = 1;
        var _j = PLATFORMS - 1;
        while (_j >= 0)
        {
            if (ds_grid_get(dg_platform, _j, 0) == State_SLEEP)
            {
            }
            else
            {
                _x = ds_grid_get(dg_platform, _j, 2) << 3;
                _y = ds_grid_get(dg_platform, _j, 3) << 3;
                _w = ds_grid_get(dg_platform, _j, 4) << 3;
                _h = ds_grid_get(dg_platform, _j, 5) << 3;
                if (!rectInView(_x, _y, _w, _h))
                {
                    ds_grid_set(dg_platform, _j, 0, State_SLEEP);
                    ds_grid_set(dg_platform, _j, 1, 0);
                }
                else
                {
                    _ready = 0;
                }
            }
            _j--;
        }
        if (!_ready)
        {
            break;
        }
        seq_dir = ds_grid_get(dg_restart, _i, 0);
        var _idx;
        if (seq_dir)
        {
            _idx = 0;
        }
        else
        {
            _idx = PLATFORMS - 1;
        }
        if (!ds_grid_get(dg_platform, _idx, 1) || ds_grid_get(dg_platform, _idx, 1) > DUR_START)
        {
            ds_grid_set(dg_platform, _idx, 1, DUR_START);
        }
        break;
    }
    _i--;
}
for (_i = 0; _i < PLATFORMS; _i++)
{
    var _idx;
    if (seq_dir)
    {
        _idx = _i;
    }
    else
    {
        _idx = PLATFORMS - 1 - _i;
    }
    if (ds_grid_get(dg_platform, _idx, 1))
    {
        ds_grid_set_post(dg_platform, _idx, 1, ds_grid_get(dg_platform, _idx, 1) - 1);
    }
    switch (ds_grid_get(dg_platform, _idx, 0))
    {
        case State_SLEEP:
            ds_grid_set(dg_platform, _idx, 6, 0);
            if (!_i)
            {
                if (!ds_grid_get(dg_platform, _idx, 1))
                {
                    ds_grid_set(dg_platform, _idx, 0, State_TELL);
                    ds_grid_set(dg_platform, _idx, 1, DUR_TELL);
                }
            }
            else if (ds_grid_get(dg_platform, _idx + -seq_dir, 0) == State_FULL && ds_grid_get(dg_platform, _idx + -seq_dir, 1) <= (32 + (DUR_TELL + DUR_ANIM)))
            {
                ds_grid_set(dg_platform, _idx, 0, State_TELL);
                ds_grid_set(dg_platform, _idx, 1, DUR_TELL);
            }
            break;
        case State_TELL:
            if (!ds_grid_get(dg_platform, _idx, 1))
            {
                ds_grid_set(dg_platform, _idx, 0, State_ANIM_IN);
                ds_grid_set(dg_platform, _idx, 1, DUR_ANIM);
            }
            break;
        case State_ANIM_IN:
            if (!ds_grid_get(dg_platform, _idx, 1))
            {
                var _CLM = ds_grid_get(dg_platform, _idx, 2);
                var _ROW = ds_grid_get(dg_platform, _idx, 3);
                var _CLMS = ds_grid_get(dg_platform, _idx, 4);
                var _ROWS = ds_grid_get(dg_platform, _idx, 5);
                var _j = (_CLMS * _ROWS) - 1;
                while (_j >= 0)
                {
                    var _clm = _CLM + (_j % _CLMS);
                    var _row = _ROW + (_j div _CLMS);
                    ds_grid_set(global.dg_solid, _clm, _row, 1);
                    ds_grid_set(dg_platform, _idx, 6, 1);
                    ds_grid_set(g.dg_RmTile_TempSolid, _clm, _row, 1);
                    _j--;
                }
                if (rectInView(_CLM << 3, _ROW << 3, _CLMS << 3, _ROWS << 3))
                {
                    aud_play_sound(get_audio_theme_track("_BlockBreak"));
                }
                ds_grid_set(dg_platform, _idx, 0, State_FULL);
                ds_grid_set(dg_platform, _idx, 1, DUR_FULL);
            }
            break;
        case State_FULL:
            ds_grid_set(dg_platform, _idx, 6, 1);
            if (!ds_grid_get(dg_platform, _idx, 1))
            {
                var _CLM = ds_grid_get(dg_platform, _idx, 2);
                var _ROW = ds_grid_get(dg_platform, _idx, 3);
                var _CLMS = ds_grid_get(dg_platform, _idx, 4);
                var _ROWS = ds_grid_get(dg_platform, _idx, 5);
                if (rectInView(_CLM << 3, _ROW << 3, _CLMS << 3, _ROWS << 3))
                {
                    aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
                }
                ds_grid_set(dg_platform, _idx, 0, State_ANIM_OUT);
                ds_grid_set(dg_platform, _idx, 1, DUR_ANIM);
            }
            break;
        case State_ANIM_OUT:
            if (!ds_grid_get(dg_platform, _idx, 1))
            {
                var _CLM = ds_grid_get(dg_platform, _idx, 2);
                var _ROW = ds_grid_get(dg_platform, _idx, 3);
                var _CLMS = ds_grid_get(dg_platform, _idx, 4);
                var _ROWS = ds_grid_get(dg_platform, _idx, 5);
                var _j = (_CLMS * _ROWS) - 1;
                while (_j >= 0)
                {
                    var _clm = _CLM + (_j % _CLMS);
                    var _row = _ROW + (_j div _CLMS);
                    ds_grid_set(global.dg_solid, _clm, _row, 0);
                    ds_grid_set(dg_platform, _idx, 6, 0);
                    ds_grid_set(g.dg_RmTile_TempSolid, _clm, _row, 0);
                    _j--;
                }
                ds_grid_set(dg_platform, _idx, 0, State_SLEEP);
                ds_grid_set(dg_platform, _idx, 1, DUR_SLEEP * !_i);
            }
            break;
    }
}
