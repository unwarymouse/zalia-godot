switch (sub_state)
{
    case STATE_IDLE:
        if (timer)
        {
            timer--;
            break;
        }
        if (ver == 1 && complete)
        {
            timer = 0;
            sub_state = STATE_COMPLETE;
        }
        var _change = 0;
        var _all_pressed = 1;
        with (SwchB)
        {
            if (!pressed)
            {
                _all_pressed = 0;
                break;
            }
        }
        switch (ver)
        {
            case 1:
                _change = !complete && _all_pressed;
                complete = complete || _all_pressed;
                break;
            case 2:
                if (complete != _all_pressed)
                {
                    _change = 1;
                    complete = _all_pressed;
                }
                break;
            case 3:
                if (complete != _all_pressed)
                {
                    _change = 1;
                    complete = _all_pressed;
                }
                break;
            case 4:
                if (complete != _all_pressed)
                {
                    _change = 1;
                    complete = _all_pressed;
                }
                break;
        }
        if (_change)
        {
            timer = 0;
            sub_state = STATE_CHANGING1;
        }
        break;
    case STATE_CHANGING1:
        if (timer)
        {
            timer--;
            break;
        }
        g.pc_lock = 16777215;
        switch (ver)
        {
            case 1:
                if (complete)
                {
                    ds_map_set(f.dm_challenges, challenge_id + "_Complete", 1);
                    with (SwchB)
                    {
                        complete = other.complete;
                    }
                }
                break;
            case 2:
                ds_map_set(f.dm_challenges, challenge_id + "_Complete", complete);
                break;
            case 3:
                ds_map_set(f.dm_challenges, challenge_id + "_Complete", complete);
                break;
            case 4:
                with (SwchB)
                {
                    complete = other.complete;
                }
                break;
        }
        timer = DUR_DELAY2;
        sub_state = STATE_CHANGING2;
        break;
    case STATE_CHANGING2:
        if (timer)
        {
            timer--;
            break;
        }
        switch (ver)
        {
            case 1:
                if (complete && locked_door)
                {
                    locked_door.counter = -1;
                }
                break;
            case 2:
                Challenge_SwitchB_update_1a(!complete);
                break;
            case 3:
                with (Exit)
                {
                    if (exitNum == 0)
                    {
                        open = other.complete;
                        if (open)
                        {
                            doorway_spr = g.Doorway1_SPR;
                        }
                        else
                        {
                            doorway_spr = 717;
                        }
                        aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
                        break;
                    }
                }
                break;
        }
        timer = DUR_DELAY3;
        sub_state = STATE_CHANGING3;
        break;
    case STATE_CHANGING3:
        if (timer)
        {
            timer--;
            break;
        }
        g.pc_lock = 0;
        timer = 0;
        sub_state = STATE_COMPLETE1;
        break;
    case STATE_COMPLETE1:
        if (timer)
        {
            timer--;
            break;
        }
        timer = 0;
        sub_state = STATE_COMPLETE2;
        break;
    case STATE_COMPLETE2:
        if (timer)
        {
            timer--;
            break;
        }
        timer = 0;
        sub_state = STATE_COMPLETE;
        break;
    case STATE_COMPLETE:
        if (timer)
        {
            timer--;
            break;
        }
        g.pc_lock = 0;
        switch (ver)
        {
            case 1:
                timer = 0;
                break;
            case 2:
                timer = 0;
                sub_state = STATE_IDLE;
                break;
            case 3:
                timer = 0;
                sub_state = STATE_IDLE;
                break;
        }
        break;
}
if (ver == 4)
{
    var _Waterfall_COUNT = val(ds_map_find_value(Water_dm, "_Waterfall_Count"));
    if (_Waterfall_COUNT)
    {
        with (BurnableMgr)
        {
            var _COUNT = ds_grid_width(dg_Burnable);
            for (var _i = 0; _i < _COUNT; _i++)
            {
                if (ds_grid_get(dg_Burnable, _i, 2))
                {
                    var _x = ds_grid_get(dg_Burnable, _i, 5);
                    var _y = ds_grid_get(dg_Burnable, _i, 6);
                    for (var _j = 0; _j < _Waterfall_COUNT; _j++)
                    {
                        var _datakey0 = "_Waterfall" + hex_str(_j + 1);
                        if (val(ds_map_find_value(other.Water_dm, _datakey0 + "_Active")))
                        {
                            var _w = val(ds_map_find_value(other.Water_dm, _datakey0 + "_Current" + "_Width"));
                            if (_w > 8)
                            {
                                var _h = val(ds_map_find_value(other.Water_dm, _datakey0 + "_Current" + "_Height"));
                                var _xl = val(ds_map_find_value(other.Water_dm, _datakey0 + "_Current" + "_XL"));
                                var _yt = val(ds_map_find_value(other.Water_dm, _datakey0 + "_Current" + "_YT"));
                                if (pointInRect(_x, _y, _xl, _yt, _w, _h))
                                {
                                    ds_grid_set(dg_Burnable, _i, 2, 0);
                                    ds_grid_set(dg_Burnable, _i, 3, 0);
                                    ds_grid_set(dg_Burnable, _i, 4, 0);
                                }
                            }
                        }
                    }
                }
            }
        }
        if (sub_state != STATE_IDLE)
        {
            for (var _i = 0; _i < _Waterfall_COUNT; _i++)
            {
                var _datakey0 = "_Waterfall" + hex_str(_i + 1);
                if (val(ds_map_find_value(Water_dm, _datakey0 + "_Active")))
                {
                    if (val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Width")) > 2)
                    {
                        if (!(g.counter1 & 7))
                        {
                            ds_map_set(Water_dm, _datakey0 + "_Current" + "_Width", val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Width")) - 2);
                            ds_map_set(Water_dm, _datakey0 + "_Current" + "_XL", val(ds_map_find_value(Water_dm, _datakey0 + "_XL")) + ((val(ds_map_find_value(Water_dm, _datakey0 + "_Width")) - val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Width"))) >> 1));
                        }
                    }
                    else
                    {
                        ds_map_set(Water_dm, _datakey0 + "_Current" + "_YT", val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_YT")) + 1 + (g.counter1 & 1));
                        ds_map_set(Water_dm, _datakey0 + "_Current" + "_Height", val(ds_map_find_value(Water_dm, _datakey0 + "_Height")) - (val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_YT")) - val(ds_map_find_value(Water_dm, _datakey0 + "_YT"))));
                        if (!val(ds_map_find_value(Water_dm, _datakey0 + "_Current" + "_Height")))
                        {
                            ds_map_set(Water_dm, _datakey0 + "_Active", 0);
                        }
                    }
                }
            }
        }
    }
}
