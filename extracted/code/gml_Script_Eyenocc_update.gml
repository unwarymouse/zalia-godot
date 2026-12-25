GO_update_cam_vars();
if (Jiggle_timer)
{
    Jiggle_timer--;
}
switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        Eye_state = Eye_state_OPEN_HALF;
        if ((sequence_num >> 4) < val(ds_map_find_value(dm, "_Sequence_Count")))
        {
            if (ocsHV1(id))
            {
                GOB_body_collide_pc_sword();
                if (cs & 32)
                {
                    Jiggle_timer = Jiggle_DURATION1;
                    hp = ds_list_find_value(g.dl_HP, HP_IDX);
                    sequence_num += 16;
                    sequence_num &= 240;
                    sequence_num |= 1;
                    if (!is_undefined(dk_spawn))
                    {
                        ds_map_set(f.dm_quests, dk_spawn + "_Sequence" + "_Num", sequence_num);
                    }
                    Source_xl = xl;
                    Source_yt = yt;
                    Destination_xl = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_X"), Source_xl);
                    Destination_yt = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_Y"), Source_yt);
                    hspd = (SPEED1 * sign(Destination_xl - Source_xl)) & 255;
                    vspd = (SPEED1 * sign(Destination_yt - Source_yt)) & 255;
                    if (hspd || vspd)
                    {
                        timer = 0;
                        sub_state = sub_state_MOVING;
                    }
                }
            }
        }
        else
        {
            Eye_state = Eye_state_CLOSED;
        }
        break;
    case sub_state_MOVING:
        Eye_state = Eye_state_OPEN_FULL;
        if (timer)
        {
            break;
        }
        var _xl_PREV = xl;
        var _yt_PREV = yt;
        if (hspd)
        {
            updateX();
        }
        if (vspd)
        {
            updateY();
        }
        if (rectInRect(_xl_PREV, _yt_PREV, ww, hh, Source_xl, Source_yt, ww, hh) && !rectInRect(xl, yt, ww, hh, Source_xl, Source_yt, ww, hh))
        {
            var _i = (hh >> 3) - 1;
            while (_i >= 0)
            {
                var _j = (ww >> 3) - 1;
                while (_j >= 0)
                {
                    tile_change_1a(0, Source_xl + (_j << 3), Source_yt + (_i << 3), -1, 0, 0);
                    _j--;
                }
                _i--;
            }
        }
        var _destination_reached = 0;
        if (hspd & 128)
        {
            _destination_reached = xl <= Destination_xl;
        }
        else if (hspd)
        {
            _destination_reached = xl >= Destination_xl;
        }
        else if (vspd & 128)
        {
            _destination_reached = yt <= Destination_yt;
        }
        else if (vspd)
        {
            _destination_reached = yt >= Destination_yt;
        }
        if (_destination_reached)
        {
            hspd = 0;
            vspd = 0;
            set_xy(id, Destination_xl + ww_, Destination_yt + hh_);
            Source_xl = xl;
            Source_yt = yt;
            var _i = (hh >> 3) - 1;
            while (_i >= 0)
            {
                var _j = (ww >> 3) - 1;
                while (_j >= 0)
                {
                    tile_change_1a(0, xl + (_j << 3), yt + (_i << 3), -1, 0, 1);
                    _j--;
                }
                _i--;
            }
            if ((sequence_num & 15) < val(ds_map_find_value(dm, "_Sequence" + string(sequence_num >> 4) + "_Count")))
            {
                sequence_num++;
                Destination_xl = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_X"), Source_xl);
                Destination_yt = val(ds_map_find_value(dm, "_Sequence" + hex_str(sequence_num) + "_Y"), Source_yt);
                hspd = (SPEED1 * sign(Destination_xl - Source_xl)) & 255;
                vspd = (SPEED1 * sign(Destination_yt - Source_yt)) & 255;
                timer = 6;
            }
            else
            {
                timer = 0;
                sub_state = sub_state_IDLE;
            }
        }
        break;
}
update_EF11();
