var _X_PREV = x;
var _Y_PREV = y;
hspd = 0;
vspd = 0;
switch (sub_state)
{
    case sub_state_IDLE:
        if (Trigger_state == 0 && Trigger_xl >= 0 && Trigger_yt >= 0 && !global.pc.ogr)
        {
            if (rectInRect(global.pc.csBtm1X, global.pc.csBtm1Y - TriggerHB_h, global.pc.csBtm2X - global.pc.csBtm1X, TriggerHB_h, TriggerHB_xl, TriggerHB_yt, TriggerHB_w, TriggerHB_h))
            {
                Trigger_state = 1;
                if (Trigger_type == 2)
                {
                    aud_play_combo1(19);
                }
                sub_state = sub_state_DELAY;
                break;
            }
        }
        break;
    case sub_state_DELAY:
        if (DELAY_timer)
        {
            DELAY_timer--;
            break;
        }
        sub_state = sub_state_TELL;
        break;
    case sub_state_TELL:
        if (TELL_timer)
        {
            TELL_timer--;
            break;
        }
        sub_state = sub_state_ATTACK;
        break;
    case sub_state_ATTACK:
        SmasherTrap01_update_ATTACK();
        break;
    case sub_state_DONE:
        break;
}
BodyHB_can_draw = 1;
update_body_hb();
update_go_xy_on_moving_platform(x - _X_PREV, y - _Y_PREV);
update_EF11();
