ds_list_set(Audio.dl_snd_fire, 1, argument[0]);
if (argument_count > 1)
{
    ds_list_set(Audio.dl_snd_fire, 2, clamp(argument[1], 0, 1));
}
else
{
    ds_list_set(Audio.dl_snd_fire, 2, -1);
}
