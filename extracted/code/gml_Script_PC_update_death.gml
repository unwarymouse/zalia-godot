if (global.pc.is_dead && !global.pc.stun_timer)
{
    global.BackgroundColor_at_death = background_colour;
    global.pc.is_dead = 0;
    global.pc.state = global.pc.state_DEAD;
    audio_stop_sound(Audio.mus_rm_inst);
    aud_play_sound(get_audio_theme_track("_PC_Death"));
    room_goto_(3);
    return 1;
}
return 0;
