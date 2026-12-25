switch (sub_state)
{
    case SUB_STATE_CHLG_1A:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        var _complete = 1;
        with (Torch)
        {
            if (!is_lit)
            {
                _complete = 0;
                break;
            }
        }
        if (_complete)
        {
            sub_state = SUB_STATE_CHLG_1B;
        }
        break;
    case SUB_STATE_CHLG_1B:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        var _i = ds_grid_width(g.dg_tile_anim) - 1;
        while (_i >= 0)
        {
            if (ds_grid_get(g.dg_tile_anim, _i, 0) == 163 || ds_grid_get(g.dg_tile_anim, _i, 0) == 171)
            {
                ds_grid_set(g.dg_tile_anim, _i, 1, 0);
                ds_grid_set(g.dg_tile_anim, _i, 3, 0);
                ds_grid_set(g.dg_tile_anim, _i, 7, 1);
            }
            _i--;
        }
        var _ar_tid = tile_get_ids_at_depth(BreakTile_DEPTH);
        _i = array_length_1d(_ar_tid) - 1;
        while (_i >= 0)
        {
            if (!tile_exists(_ar_tid[_i]))
            {
            }
            else
            {
                var _clm = tile_get_x(_ar_tid[_i]) >> 3;
                var _row = tile_get_y(_ar_tid[_i]) >> 3;
                var _x = _clm << 3;
                _y = _row << 3;
                ds_grid_set(g.dg_RmTile_Break, _clm, _row, 0);
                tile_change_1a(BreakTile_DEPTH, _x, _y, 0, -1, 0, 0, 0);
            }
            _i--;
        }
        _ar_tid = 0;
        tile_layer_delete(BreakTile_DEPTH);
        var _y = GROUND_ROW << 3;
        for (_i = GROUND_CLM; _i < g.rm_clms; _i++)
        {
            if (ds_grid_get(global.dg_solid, _i, GROUND_ROW))
            {
                break;
            }
            var _x = _i << 3;
            tile_change_1a(128, _x, _y, 7, 160, 2);
        }
        aud_play_sound(get_audio_theme_track("_BlockBreak"));
        aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
        facing_dir = sign_(x < g.rm_w_);
        aud_play_sound(SND_REVEAL);
        sub_state = SUB_STATE_ACTV;
        break;
    case SUB_STATE_ACTV:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        Kakusu_update();
        break;
}
