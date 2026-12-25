var _inst = 0;
with (Audio)
{
    var _PRIORITY = 255;
    if (argument_count > 1 && argument[1] != -1)
    {
        _PRIORITY = argument[1];
    }
    var _LOOP = 0;
    if (argument_count > 2 && argument[2] != -1)
    {
        _LOOP = argument[2];
    }
    var _VOLUME = val(ds_map_find_value(dm, audio_get_name(argument[0]) + "_Volume"), 1);
    if (argument_count > 3 && argument[3] != -1)
    {
        _VOLUME = argument[3];
    }
    _VOLUME = clamp(_VOLUME, 0, 1);
    var _THEME = undefined;
    if (argument_count > 4)
    {
        _THEME = argument[4];
    }
    if (sound_is_audio_group(argument[0], 1))
    {
        if (mus_rm_body && audio_is_playing(mus_rm_body) && val(ds_map_find_value(dm, "_SceneMusicThemeException02" + audio_get_name(mus_rm_body))) && !is_undefined(_THEME) && val(ds_map_find_value(dm, "_SceneMusicThemeException02" + string(_THEME))) && audio_get_name(mus_rm_body) != audio_get_name(argument[0]))
        {
            mus_asset_name_interrupted = audio_get_name(mus_rm_body);
        }
        audio_group_stop_all(1);
        _inst = audio_play_sound(argument[0], _PRIORITY, _LOOP);
        mus_rm_inst = _inst;
        if (!is_undefined(_THEME))
        {
            if (ds_map_size(dm_music_inst) > 255)
            {
                ds_map_clear(dm_music_inst);
            }
            ds_map_set(dm_music_inst, string(_inst) + "_Theme", _THEME);
            ds_map_set(dm_music_inst, string(_inst) + "_Loop", _LOOP);
            ds_map_set(dm_music_inst, string(_inst) + "_Audio" + "_Asset" + "_Name", audio_get_name(mus_rm_inst));
        }
    }
    else
    {
        audio_stop_sound(argument[0]);
        _inst = audio_play_sound(argument[0], _PRIORITY, _LOOP);
    }
    if (_inst)
    {
        audio_sound_gain(_inst, _VOLUME, 0);
    }
}
return _inst;
