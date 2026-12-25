var _THEME = argument[0];
var _return_set = ds_list_find_value(Audio.dl_AUDIO_SETS, 0);
with (Audio)
{
    if (!string_pos("RANDOM", string_upper(audio_set)))
    {
        _return_set = audio_set;
    }
    else
    {
        var _TRACK_COUNT = val(ds_map_find_value(dm, _THEME + "_Track" + "_Count"));
        if (_TRACK_COUNT > 1)
        {
            switch (audio_set)
            {
                default:
                    var _NUM = irandom(_TRACK_COUNT - 1) + 1;
                    _return_set = val(ds_map_find_value(dm, _THEME + "_Track" + hex_str(_NUM) + "_Set"), _return_set);
                    break;
                case "_RandomCustom":
                    var _DK1 = "_Unique_Track";
                    var _COUNT = val(ds_map_find_value(dm, _THEME + _DK1 + "_Count" + "_Music"));
                    if (_COUNT)
                    {
                        var _dl_sets = ds_list_create();
                        for (var _i = 1; _i <= _COUNT; _i++)
                        {
                            var _set = ds_map_find_value(dm, _THEME + _DK1 + "_Music" + hex_str(_i) + "_Set");
                            if (!is_undefined(_set) && val(ds_map_find_value(dm_random_custom, _THEME + hex_str(_i) + "_Qualified")))
                            {
                                ds_list_add(_dl_sets, _set);
                            }
                        }
                        if (ds_list_size(_dl_sets))
                        {
                            ds_list_shuffle(_dl_sets);
                            _return_set = ds_list_find_value(_dl_sets, 0);
                        }
                        ds_list_destroy(_dl_sets);
                        _dl_sets = undefined;
                    }
                    else
                    {
                        var _NUM = irandom(_TRACK_COUNT - 1) + 1;
                        _return_set = val(ds_map_find_value(dm, _THEME + _DK1 + hex_str(_NUM) + "_Set"), _return_set);
                    }
                    break;
            }
        }
    }
}
return _return_set;
