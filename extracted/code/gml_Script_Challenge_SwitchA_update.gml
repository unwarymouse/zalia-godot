with (SwchA)
{
    if (!is_undefined(scr_update))
    {
        script_execute(scr_update);
    }
}
switch (sub_state)
{
    case STATE_INCM:
        var _complete = 1;
        with (SwchA)
        {
            if (sub_state != SUB_ST_GOAL)
            {
                _complete = 0;
                break;
            }
        }
        if (!_complete)
        {
            break;
        }
        with (SwchA)
        {
            sub_state = SUB_ST_COMP;
        }
        ds_map_set(f.dm_challenges, challenge_id + "_Complete", 1);
        timer = DUR_DELAY_CMP1;
        sub_state = STATE_CMP1;
        break;
    case STATE_CMP1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        with (SwchA)
        {
            var _diff = 3 * DIR_IN;
            if (orientation & 1)
            {
                set_xlyt(id, GOAL_XX, GOAL_YY + _diff);
            }
            else
            {
                set_xlyt(id, GOAL_XX + _diff, GOAL_YY);
            }
            sub_state = SUB_ST_COMP;
        }
        aud_play_sound(get_audio_theme_track("_ElevatorMove"));
        aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
        aud_play_sound(get_audio_theme_track("_Stab"));
        timer = DUR_DELAY_CMP2;
        sub_state = STATE_CMP2;
        break;
    case STATE_CMP2:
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
        sub_state = STATE_CMP3;
        break;
    case STATE_CMP3:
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
