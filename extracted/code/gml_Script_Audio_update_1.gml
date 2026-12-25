if (keyboard_check_pressed(TOGGLE_SOUND_KEY))
{
    aud_toggle_snd();
}
if (keyboard_check_pressed(TOGGLE_MUSIC_KEY))
{
    aud_toggle_mus();
}
if (ds_list_find_value(dl_snd_fire, 1))
{
    if (!audio_is_playing(ds_list_find_value(dl_snd_fire, 0)) || !ds_list_find_value(dl_snd_fire, 3))
    {
        ds_list_set(dl_snd_fire, 3, ds_list_find_value(dl_snd_fire, 4));
        if (SND_FIRE_VER == 1)
        {
            ds_list_set(dl_snd_fire, 0, ds_list_find_value(dl_snd_fire, irandom(3) + 5));
        }
        if (ds_list_find_value(dl_snd_fire, 2) == -1)
        {
            aud_play_sound(ds_list_find_value(dl_snd_fire, 0));
        }
        else
        {
            aud_play_sound(ds_list_find_value(dl_snd_fire, 0), ds_list_find_value(dl_snd_fire, 2));
        }
    }
    if (ds_list_find_value(dl_snd_fire, 3))
    {
        ds_list_set_post(dl_snd_fire, 3, ds_list_find_value(dl_snd_fire, 3) - 1);
    }
}
else
{
    audio_stop_sound(ds_list_find_value(dl_snd_fire, 0));
}
ds_list_set(dl_snd_fire, 1, 0);
ds_list_set(dl_snd_fire, 2, -1);
