with (Audio)
{
    Audio_update_1();
    Audio_update_2();
    if (rm_music_theme == "_Title" && g.ChangeRoom_timer <= 0)
    {
        if (audio_get_name(timing_sound_inst) != audio_get_name(snd_Default_Title_Intro_no_volume) && audio_get_name(timing_sound_inst) != audio_get_name(snd_Default_Title_no_volume))
        {
            timing_sound_inst = aud_play_sound(3, 1, 0);
        }
        else if (audio_get_name(timing_sound_inst) == audio_get_name(snd_Default_Title_Intro_no_volume) && !audio_is_playing(timing_sound_inst))
        {
            timing_sound_inst = aud_play_sound(4, 1, 1);
        }
    }
    if (mus_rm_inst && audio_is_playing(mus_rm_inst))
    {
        mus_rm_pos_prev = mus_rm_pos_curr;
        mus_rm_pos_curr = audio_sound_get_track_position(mus_rm_inst);
    }
    else
    {
        mus_rm_pos_prev = 0;
        mus_rm_pos_curr = 0;
    }
    if (timing_sound_inst && audio_is_playing(timing_sound_inst))
    {
        timing_sound_position_prev = timing_sound_position_curr;
        timing_sound_position_curr = audio_sound_get_track_position(timing_sound_inst);
    }
    else
    {
        timing_sound_position_prev = 0;
        timing_sound_position_curr = 0;
    }
    if (mus_rm_inst && audio_is_playing(mus_rm_inst) && mus_rm_body && audio_get_name(mus_rm_inst) == audio_get_name(mus_rm_body))
    {
        mus_rm_body_last_pos = audio_sound_get_track_position(mus_rm_inst);
    }
}
