if (!greeting_played && ocsH1(id))
{
    greeting_played = 1;
    aud_play_sound(get_audio_theme_track("_Fairy_Greeting"));
}
GOB_update_2();
switch (sub_state)
{
    case SUB_STATE_IDLE:
        if (!(cs & 16))
        {
            break;
        }
        g.pc_lock = 16777215;
        g.StatRestore_timer_hp = get_stat_max("_Heart");
        sub_state = SUB_STATE_RSTR;
        break;
    case SUB_STATE_RSTR:
        var _DURATION = p.Flash_Pal_timer | 16;
        p.Flash_Pal_timer = _DURATION;
        p.SpellFlash_PC_timer = _DURATION;
        if (!g.StatRestore_timer_hp)
        {
            g.pc_lock = 0;
            state = 0;
        }
        break;
}
