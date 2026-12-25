update_EF11();
switch (sub_state)
{
    case STATE_INCOMPLETE:
        var _complete = 1;
        var _i = ds_list_size(dl_switch) - 1;
        while (_i >= 0)
        {
            if (ds_list_find_value(dl_switch, _i).pressed)
            {
            }
            else
            {
                _complete = 0;
                break;
            }
            _i--;
        }
        if (!_complete)
        {
            break;
        }
        _i = ds_list_size(dl_switch) - 1;
        while (_i >= 0)
        {
            with (ds_list_find_value(dl_switch, _i))
            {
                complete = 1;
                pressed = 1;
            }
            _i--;
        }
        _i = (CLMS * ROWS) - 1;
        while (_i >= 0)
        {
            ds_grid_set(global.dg_solid, (xl >> 3) + (_i % CLMS), (yt >> 3) + (_i div CLMS), 0);
            _i--;
        }
        timer = DUR_DELAY_CMP2;
        sub_state = STATE_COMPLETE1;
        break;
    case STATE_COMPLETE1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        if (g.counter1 & 3)
        {
            break;
        }
        set_xlyt(id, xl + 1, yt);
        aud_play_sound(snd_move);
        if (xl < (GOAL_CLM << 3))
        {
            break;
        }
        set_xlyt(id, GOAL_CLM << 3, yt);
        var _i = (CLMS * ROWS) - 1;
        while (_i >= 0)
        {
            ds_grid_set(global.dg_solid, (xl >> 3) + (_i % CLMS), (yt >> 3) + (_i div CLMS), 1);
            _i--;
        }
        timer = DUR_DELAY_CMP2;
        sub_state = STATE_COMPLETE2;
        break;
    case STATE_COMPLETE2:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        timer = 0;
        sub_state = STATE_COMPLETE3;
        break;
    case STATE_COMPLETE3:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        break;
}
