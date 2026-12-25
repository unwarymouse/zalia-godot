if (timer1)
{
    timer1--;
}
switch (sub_state)
{
    case ST_SUB1_CHCK:
        for (var _i = 0; _i < ROWS; _i++)
        {
            for (var _j = 0; _j < CLMS; _j++)
            {
                var _clm = (xl >> 3) + (_j << 1);
                var _row = (yt >> 3) + (_i << 1);
                var _val1 = !!ds_grid_get(dg_config, _j, _i);
                var _val2 = ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255;
                if (_val1 != isVal(_val2, 160, 168))
                {
                    exit;
                }
            }
        }
        ds_map_set(f.dm_challenges, challenge_id + "_Complete", 1);
        with (Spawner_FallingBlock)
        {
            state = 0;
            if (g.mod_destroy_go_on_death && !state)
            {
                GO_destroy_1a();
            }
            break;
        }
        var _Y = (viewYT() >> 4) << 4;
        _Y += (((yt >> 3) & 1) << 3);
        var _ROWS = ((yt + 16) - _Y) >> 4;
        timer1 = 255;
        timer = 32;
        sub_state = ST_SUB1_CLEN;
        break;
    case ST_SUB1_CLEN:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            exit;
        }
        if (!(g.counter1 & 3))
        {
            exit;
        }
        if (timer1)
        {
            var _Y = (viewYT() >> 4) << 4;
            _Y += (((yt >> 3) & 1) << 3);
            var _ROWS = ((yt + 16) - _Y) >> 4;
            var _COUNT = CLMS * _ROWS;
            for (var _i = 0; _i < _COUNT; _i++)
            {
                var _clm = (xl >> 3) + ((_i % CLMS) << 1);
                var _row = (_Y >> 3) + ((_i div CLMS) << 1);
                if (isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255, 160, 168))
                {
                    break_block(_clm, _row);
                    exit;
                }
            }
        }
        timer1 = 0;
        timer = 12;
        sub_state = ST_SUB1_SPWN;
        break;
    case ST_SUB1_SPWN:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            exit;
        }
        switch (ver)
        {
            case 1:
                break;
            case 2:
                with (BlckB)
                {
                    if (Chain_hang)
                    {
                        Chain_connected = 0;
                    }
                    else
                    {
                        var _DEPTH = 144;
                        var _X = xl - 8;
                        var _Y = yt + 8;
                        tile_change_1a(_DEPTH, _X + 0, _Y + 0, 0, 0, 0);
                        tile_change_1a(_DEPTH, _X + 24, _Y + 0, 0, 0, 0);
                        tile_change_1a(_DEPTH, _X + 8, _Y + 8, 0, 0, 0);
                        tile_change_1a(_DEPTH, _X + 16, _Y + 8, 0, 0, 0);
                    }
                    break;
                }
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
                aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
                timer = 4;
                sub_state = ST_SUB1_END;
                break;
            case 3:
                break;
        }
        break;
    case ST_SUB1_END:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            exit;
        }
        aud_play_sound(get_audio_theme_track("_Secret"));
        instance_destroy();
        exit;
        break;
}
