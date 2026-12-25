switch (sub_state)
{
    case sub_state_IDLE:
        if (!global.pc.ogr)
        {
            if (pointInRect(global.pc.cp1X, global.pc.cp1Y, trigger_x - 16, trigger_y - 8, 32, 16))
            {
                var _TRAP_COUNT = ds_grid_width(Trap_dg);
                for (var _i = 0; _i < _TRAP_COUNT; _i++)
                {
                    ds_grid_get(Trap_dg, _i, 0).sub_state = ds_grid_get(Trap_dg, _i, 0).sub_state_DELAY;
                    ds_grid_get(Trap_dg, _i, 0).timer = ds_grid_get(Trap_dg, _i, 2);
                }
                sub_state = sub_state_DONE;
                break;
            }
        }
        break;
    case sub_state_TELL:
        if (timer)
        {
            break;
        }
        sub_state = sub_state_ATTACK;
        break;
    case sub_state_ATTACK:
        break;
    case sub_state_DONE:
        break;
}
