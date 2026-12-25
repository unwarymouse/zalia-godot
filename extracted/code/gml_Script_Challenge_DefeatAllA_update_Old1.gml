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
        var _dk = "";
        var _COUNT = ds_grid_width(dg_status);
        for (var i = 0; i < _COUNT; i++)
        {
            _dk = ds_grid_get(dg_status, i, 1);
            if (ds_grid_get(dg_status, i, 2))
            {
                continue;
            }
            with (GOB1)
            {
                if (dk_spawn == _dk)
                {
                    ds_grid_set(other.dg_status, i, 2, 1);
                    ds_grid_set(other.dg_status, i, 0, id);
                    break;
                }
            }
        }
        for (var i = 0; i < _COUNT; i++)
        {
            var _inst = ds_grid_get(dg_status, i, 0);
            if (!ds_grid_get(dg_status, i, 2) || ds_grid_get(dg_status, i, 3) >= val(ds_map_find_value(f.dm_quests, "_Defeated_" + ds_grid_get(dg_status, i, 1))))
            {
                _complete = 0;
                break;
            }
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
