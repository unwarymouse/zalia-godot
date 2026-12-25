if (g.room_type != "A")
{
    exit;
}
with (Audio)
{
    if (LowHPSound_HP_AMT <= f.hp)
    {
        LowHPSound_counter1 = 0;
        LowHPSound_counter2 = 0;
        exit;
    }
    if (LowHPSound_counter1 >= LowHPSound_PLAY_LIMIT1)
    {
        LowHPSound_counter2++;
    }
    if (!g.game_end_state)
    {
        if (!g.mod_LOW_HP_SOUND || LowHPSound_counter1 < LowHPSound_PLAY_LIMIT1 || !(LowHPSound_counter2 & 127))
        {
            if (!audio_is_playing(get_audio_theme_track("_LowHPBeep")))
            {
                aud_play_sound(get_audio_theme_track("_LowHPBeep"));
                LowHPSound_counter1++;
            }
        }
    }
}
