if (audio_sound_get_gain(snd_gain) > 0)
{
    audio_group_set_gain(2, 0, 0);
}
else
{
    audio_group_set_gain(2, Audio.snd_vol / 10, 0);
}
