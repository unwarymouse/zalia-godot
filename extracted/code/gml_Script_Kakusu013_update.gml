switch (sub_state)
{
    case SUB_STATE_IDLE:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        break;
    case SUB_STATE_REVL:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        facing_dir = 1;
        hspd = (hspd_jump * facing_dir) & 255;
        vspd = VSPD_REVEAL;
        ogr = 1;
        aud_play_sound(SND_REVEAL);
        sub_state = SUB_STATE_ACTV;
        break;
    case SUB_STATE_ACTV:
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        Kakusu_update();
        break;
}
