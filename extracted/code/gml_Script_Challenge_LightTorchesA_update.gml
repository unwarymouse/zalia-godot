switch (sub_state)
{
    case SUB_STATE_INCM_1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        var _complete = 1;
        var _i = ds_grid_width(dg_torches) - 1;
        while (_i >= 0)
        {
            ds_grid_set(dg_torches, _i, 1, ds_grid_get(dg_torches, _i, 0).is_lit);
            if (!ds_grid_get(dg_torches, _i, 1))
            {
                _complete = 0;
            }
            _i--;
        }
        if (!_complete)
        {
            break;
        }
        ds_map_set(f.dm_challenges, challenge_id + "_Complete", 1);
        timer = DUR_DELAY_CMP2;
        sub_state = SUB_STATE_CMPL_1;
        break;
    case SUB_STATE_CMPL_1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        if (locked_door)
        {
            locked_door.counter = -1;
        }
        timer = DUR_DELAY_CMP2;
        sub_state = SUB_STATE_CMPL_2;
        break;
    case SUB_STATE_CMPL_2:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        sub_state = SUB_STATE_CMPL_3;
        break;
    case SUB_STATE_CMPL_3:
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
