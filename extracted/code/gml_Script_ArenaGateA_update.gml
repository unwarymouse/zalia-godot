update_EF11();
switch (sub_state)
{
    case SUB_STATE_OPEN:
        if (timer)
        {
            break;
        }
        break;
    case SUB_STATE_TRIG:
        if (timer)
        {
            break;
        }
        for (var _i = 0; _i < DOOR_ROWS; _i++)
        {
            tile_change_1a(0, xl, DOOR_Y + (_i << 3), -1, 0, 1);
        }
        timer = (DOOR_ROWS << 1 << TIMING) + 1;
        sub_state = SUB_STATE_CLOS;
        break;
    case SUB_STATE_CLOS:
        if (timer)
        {
            if (!(timer & ((1 << TIMING) - 1)))
            {
                counter++;
                aud_play_combo1(2);
            }
            break;
        }
        timer = 8;
        sub_state = SUB_STATE_CLSD;
        break;
    case SUB_STATE_CLSD:
        if (timer)
        {
            break;
        }
        sub_state = SUB_STATE_DONE;
        break;
    case SUB_STATE_DONE:
        if (timer)
        {
            break;
        }
        if (is_undefined(boss) || !instance_exists(boss) || !boss.state)
        {
            timer = 32;
            sub_state = SUB_STATE_DSTR;
        }
        break;
    case SUB_STATE_DSTR:
        if (timer)
        {
            break;
        }
        for (var _i = 0; _i < DOOR_ROWS; _i++)
        {
            tile_change_1a(0, xl, DOOR_Y + (_i << 3), -1, 0, 0);
        }
        g.pc_lock = 16777215;
        aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
        aud_play_sound(get_audio_theme_track("_EnemyDeath"));
        timer = explosion_DURATION1;
        state = state_EXPLODE;
        break;
}
