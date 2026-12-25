with (Audio)
{
    var _THEME = argument[0];
    var _track = val(ds_map_find_value(dm, _THEME + "_Default"));
    var _TRACK_COUNT = val(ds_map_find_value(dm, _THEME + "_Track" + "_Count"));
    if (_TRACK_COUNT > 1)
    {
        var _dl_SOUNDS = ds_list_create();
        switch (audio_set)
        {
            default:
                for (var _i = 1; _i <= _TRACK_COUNT; _i++)
                {
                    var _sound = ds_map_find_value(dm, _THEME + "_Track" + hex_str(_i) + "_Body");
                    if (!is_undefined(_sound))
                    {
                        if (!val(ds_map_find_value(dm, audio_get_name(_sound) + "_Rando" + "_Value" + "02")))
                        {
                            if (!val(ds_map_find_value(dm, audio_get_name(_sound) + "_Rando" + "_Value" + "01")) || !irandom(3))
                            {
                                ds_list_add(_dl_SOUNDS, _sound);
                            }
                        }
                    }
                }
                break;
            case "_RandomCustom":
                var _DK1 = "_Unique_Track";
                var _COUNT = val(ds_map_find_value(dm, _THEME + _DK1 + "_Count" + "_Music"));
                if (_COUNT)
                {
                    for (var _i = 1; _i <= _COUNT; _i++)
                    {
                        var _sound = val(ds_map_find_value(dm, _THEME + _DK1 + "_Music" + hex_str(_i) + "_Body"));
                        if (_sound && val(ds_map_find_value(dm_random_custom, _THEME + hex_str(_i) + "_Qualified")))
                        {
                            if (!val(ds_map_find_value(dm, "_Rando_Value01" + audio_get_name(_sound))) || !irandom(3))
                            {
                                ds_list_add(_dl_SOUNDS, _sound);
                            }
                        }
                    }
                }
                else
                {
                    for (var _i = 1; _i <= _TRACK_COUNT; _i++)
                    {
                        var _sound = ds_map_find_value(dm, _THEME + _DK1 + hex_str(_i) + "_Body");
                        if (!is_undefined(_sound))
                        {
                            if (!val(ds_map_find_value(dm, "_Rando_Value01" + audio_get_name(_sound))) || !irandom(3))
                            {
                                ds_list_add(_dl_SOUNDS, _sound);
                            }
                        }
                    }
                }
                break;
        }
        if (ds_list_size(_dl_SOUNDS))
        {
            ds_list_shuffle(_dl_SOUNDS);
            _track = ds_list_find_value(_dl_SOUNDS, 0);
        }
        ds_list_destroy(_dl_SOUNDS);
        _dl_SOUNDS = undefined;
    }
    return _track;
}
return 0;
