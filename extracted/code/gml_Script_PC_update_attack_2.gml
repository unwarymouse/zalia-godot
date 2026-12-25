if (!attack_phase)
{
    exit;
}
if (attack_timer)
{
    if (stab_type == 1)
    {
        switch (attack_phase)
        {
            case 1:
                PC_set_behavior(behavior_DRAWBACK);
                break;
            case 2:
                PC_set_behavior(behavior_STAB_STAND);
                break;
            case 3:
                PC_set_behavior(behavior_IDLE);
                break;
            case 4:
                PC_set_behavior(behavior_DRAWBACK);
                break;
        }
    }
    else
    {
        switch (attack_phase)
        {
            case 1:
                PC_set_behavior(behavior_STAB_CROUCH);
                break;
            case 2:
                PC_set_behavior(behavior_CROUCH);
                break;
        }
    }
}
else if ((stab_type == 1 && attack_phase == 4) || (stab_type == 0 && attack_phase == 2))
{
    attack_phase = 0;
    if (!ogr)
    {
        hspd = 0;
    }
}
else
{
    attack_phase++;
    if (attack_phase == 4)
    {
        attack_timer = attack_phase_DURATION2;
    }
    else
    {
        attack_timer = attack_phase_DURATION1;
    }
    if (stab_type == 1 && attack_phase == 2)
    {
        aud_play_sound(get_audio_theme_track("_Stab"));
    }
}
