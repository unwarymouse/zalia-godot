if (timer)
{
    timer--;
}
switch (sub_state)
{
    case SUB_STATE_IDLE:
        if (timer)
        {
            break;
        }
        var _W = 8;
        if (wINw(global.pc.x, 1, x - (_W >> 1), _W))
        {
            g.pc_lock = 16777215;
            g.cutscene = 1;
            timer = DUR1;
            sub_state = SUB_STATE_ACTV1;
        }
        break;
    case SUB_STATE_ACTV1:
        if (TurnedIn_count)
        {
            var _i = ds_grid_width(dg_TurnedIn) - 1;
            while (_i >= 0)
            {
                if (ds_grid_get(dg_TurnedIn, _i, 2))
                {
                    ds_grid_set_post(dg_TurnedIn, _i, 2, ds_grid_get(dg_TurnedIn, _i, 2) - 1);
                }
                _i--;
            }
        }
        if (timer)
        {
            break;
        }
        if (TurnedIn_count < DEFEATED_COUNT)
        {
            var _count = ds_grid_width(dg_TurnedIn);
            for (var _i = 0; _i < _count; _i++)
            {
                if (!ds_grid_get(dg_TurnedIn, _i, 0))
                {
                    ds_grid_set(dg_TurnedIn, _i, 0, 1);
                    ds_grid_set(dg_TurnedIn, _i, 2, DUR3);
                    TurnedIn_count++;
                    ds_map_set(f.dm_quests, dk_spawn + TurnedIn_DATAKEY, TurnedIn_count);
                    aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                    timer = DUR1;
                    break;
                }
            }
        }
        else if (TurnedIn_count >= DEFEATED_GOAL)
        {
            var _i = ds_grid_width(dg_TurnedIn) - 1;
            while (_i >= 0)
            {
                ds_grid_set(dg_TurnedIn, _i, 2, 0);
                _i--;
            }
            aud_play_sound(get_audio_theme_track("_Secret"));
            timer = 0;
            sub_state = SUB_STATE_OPEN1;
        }
        else
        {
            timer = 0;
            sub_state = SUB_STATE_DONE;
        }
        break;
    case SUB_STATE_OPEN1:
        if (timer)
        {
            break;
        }
        if (rows_up < ROWS)
        {
            rows_up++;
            set_xlyt(id, xl, spawn_yt - (rows_up << 3));
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            timer = DUR2;
        }
        else
        {
            timer = 0;
            sub_state = SUB_STATE_OPEN2;
        }
        break;
    case SUB_STATE_OPEN2:
        if (timer)
        {
            break;
        }
        with (Exit)
        {
            if ((exitNum & 255) == g.EXIT_DIR_MID)
            {
                open = 1;
                break;
            }
        }
        timer = 0;
        sub_state = SUB_STATE_DONE;
        break;
    case SUB_STATE_DONE:
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        g.cutscene = 0;
        break;
}
Cutscene_MoaiOpenMouth_1_udp();
