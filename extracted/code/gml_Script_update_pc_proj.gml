var _i = ds_list_size(g.go_mgr.dl_goc2) - 1;
while (_i >= 0)
{
    if (!ds_list_find_value(g.go_mgr.dl_goc2, _i).state)
    {
    }
    else
    {
        with (ds_list_find_value(g.go_mgr.dl_goc2, _i))
        {
            if (state)
            {
                if (timeout)
                {
                    timeout = (timeout + 1) & 255;
                }
            }
            switch (state)
            {
                case state_NORMAL:
                    BodyHB_can_draw = 1;
                    switch (TypeID)
                    {
                        case TypeID_BEAM:
                            if (timeout == CUE1)
                            {
                                disintegrate_counter = timeout;
                                state = state_EXPLODE;
                            }
                            else
                            {
                                update_pc_proj_1b();
                            }
                            break;
                        case TypeID_FIRE:
                            aud_play_fire(1);
                            update_pc_proj_1b();
                            break;
                    }
                    break;
                case state_EXPLODE:
                    update_pc_proj_1b();
                    usd_pc_proj_1b();
                    disintegrate_counter = (disintegrate_counter + 2) & 255;
                    if (!disintegrate_counter)
                    {
                        disintegrate_counter = 0;
                        state = 0;
                    }
                    break;
            }
        }
    }
    _i--;
}
