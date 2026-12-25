aud_play_sound(get_audio_theme_track("_StrikeSolid"));
if (global.pc.behavior == global.pc.behavior_STAB_DOWN)
{
    PC_set_bounce();
}
else
{
    pushback_pc_and_go(id);
}
