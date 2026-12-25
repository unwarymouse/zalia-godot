var _C1 = global.pc.xScale && !global.pc.hspd && !global.pc.vspd && !Input.held;
if (timer)
{
    timer--;
}
if (counter2 >= 0)
{
    counter2++;
}
hspd = 0;
switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        if (g.gui_state == g.gui_state_NONE)
        {
            if (_C1)
            {
                var _W = 18;
                var _H = 48;
                if (rectInRect(Headstone_x - (_W >> 1), Headstone_y - (_H >> 1), _W, _H, global.pc.x - (sprite_get_width(spr_Placement_16x32) >> 1), global.pc.y - (sprite_get_height(spr_Placement_16x32) >> 1), sprite_get_width(spr_Placement_16x32), sprite_get_height(spr_Placement_16x32)))
                {
                    counter1++;
                }
            }
            else
            {
                counter1 = 0;
                break;
            }
            if (counter1 >= DURATION1)
            {
                counter1 = 0;
                counter2 = 0;
                aud_play_sound(REVEAL_TRACK);
                timer = DURATION2;
                sub_state = sub_state_REVEAL;
            }
        }
        break;
    case sub_state_REVEAL:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_MOVING1;
        break;
    case sub_state_MOVING1:
        if (!_C1)
        {
            dl_MOVE_TO_X_idx = 0;
            counter1 = 0;
            aud_play_sound(REVEAL_TRACK);
            timer = 24;
            sub_state = sub_state_COMPLETE1;
            break;
        }
        if (timer)
        {
            break;
        }
        hspd = (HSPD1 * MOVE_DIR) & 255;
        updateX();
        if (x >= ds_list_find_value(dl_MOVE_TO_X, dl_MOVE_TO_X_idx))
        {
            dl_MOVE_TO_X_idx++;
            if (dl_MOVE_TO_X_idx >= ds_list_size(dl_MOVE_TO_X))
            {
                dl_MOVE_TO_X_idx = 0;
                set_xy(id, ds_list_find_value(dl_MOVE_TO_X, ds_list_size(dl_MOVE_TO_X) - 1), y);
                aud_play_sound(REVEAL_TRACK);
                counter2 = !(counter2 & 1);
                timer = DURATION3;
                sub_state = sub_state_COMPLETE1;
            }
            else
            {
                timer = 24;
                timer += (irandom(8) * choose(1, -1));
            }
        }
        break;
    case sub_state_COMPLETE1:
        if (timer)
        {
            break;
        }
        if (x >= ds_list_find_value(dl_MOVE_TO_X, ds_list_size(dl_MOVE_TO_X) - 1))
        {
            if (!val(ds_map_find_value(f.dm_quests, dk_spawn + "_Complete")))
            {
                item_inst = GameObject_create(x - 4, y - 12, 191, 10);
            }
            timer = 0;
            sub_state = sub_state_DONE;
        }
        else
        {
            counter1 = 0;
            dl_MOVE_TO_X_idx = 0;
            set_xy(id, Ghost_HOME_X, Ghost_HOME_Y);
            timer = 0;
            sub_state = sub_state_IDLE;
        }
        break;
    case sub_state_DONE:
        if (timer)
        {
            break;
        }
        if (!val(ds_map_find_value(f.dm_quests, dk_spawn + "_Complete")) && item_inst != -4)
        {
            if (!instance_exists(item_inst) || !item_inst.state)
            {
                ds_map_set(f.dm_quests, dk_spawn + "_Complete", 1);
            }
        }
        break;
}
if (hspd)
{
    hspd_dir = byte_dir(hspd);
}
Challenge_Secret01_udp();
