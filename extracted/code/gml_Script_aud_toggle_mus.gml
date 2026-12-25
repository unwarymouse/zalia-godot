if (audio_sound_get_gain(mus_gain) > 0)
{
    audio_group_set_gain(1, 0, 0);
}
else
{
    audio_group_set_gain(1, Audio.mus_vol / 10, 0);
}
