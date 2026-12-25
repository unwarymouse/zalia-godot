with (Audio)
{
    if (string_pos("RANDOM", string_upper(audio_set)))
    {
        return get_audio_theme_track_random(argument[0]);
    }
    else
    {
        var _DEFAULT = val(ds_map_find_value(dm, argument[0] + ds_list_find_value(dl_AUDIO_SETS, 0)));
        return val(ds_map_find_value(dm, argument[0] + audio_set), _DEFAULT);
    }
}
