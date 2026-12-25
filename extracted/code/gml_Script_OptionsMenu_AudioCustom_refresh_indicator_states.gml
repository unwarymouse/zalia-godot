with (Audio)
{
    var _DK1 = "_Indicator_State";
    var _dm = ds_map_create();
    ds_map_set(_dm, "_All_On", 1);
    ds_map_set(_dm, "_All_Off", 1);
    for (var _i = 0; _i < AudioSets_COUNT; _i++)
    {
        var _set = ds_list_find_value(dl_AUDIO_SETS, _i);
        ds_map_set(_dm, _set + "_All_On", 1);
        ds_map_set(_dm, _set + "_All_Off", 1);
    }
    var _count1 = val(ds_map_find_value(dm, "_Theme_Count_Music"));
    for (var _i = 1; _i <= _count1; _i++)
    {
        var _theme = ds_map_find_value(dm, "_Theme_Music" + hex_str(_i));
        if (!is_undefined(_theme))
        {
            ds_map_set(_dm, _theme + "_All_On", 1);
            ds_map_set(_dm, _theme + "_All_Off", 1);
        }
        var _count2 = val(ds_map_find_value(dm, _theme + "_Track" + "_Count" + "_Music"));
        for (var _j = 1; _j <= _count2; _j++)
        {
            var _set = ds_map_find_value(dm, _theme + "_Track" + "_Music" + hex_str(_j) + "_Set");
            if (val(ds_map_find_value(dm_random_custom, _theme + hex_str(_j) + "_Qualified")))
            {
                ds_map_set(_dm, "_All_Off", 0);
                if (!is_undefined(_set) && is_string(_set))
                {
                    ds_map_set(_dm, _set + "_All_Off", 0);
                }
                if (!is_undefined(_theme))
                {
                    ds_map_set(_dm, _theme + "_All_Off", 0);
                    ds_map_set(other.dm_AudioCustom, _DK1 + _theme + hex_str(_j), 2);
                }
            }
            else
            {
                ds_map_set(_dm, "_All_On", 0);
                if (!is_undefined(_set) && is_string(_set))
                {
                    ds_map_set(_dm, _set + "_All_On", 0);
                }
                if (!is_undefined(_theme))
                {
                    ds_map_set(_dm, _theme + "_All_On", 0);
                    ds_map_set(other.dm_AudioCustom, _DK1 + _theme + hex_str(_j), 0);
                }
            }
        }
    }
    for (var _i = 0; _i < AudioSets_COUNT; _i++)
    {
        var _set = ds_list_find_value(dl_AUDIO_SETS, _i);
        ds_map_set(other.dm_AudioCustom, _DK1 + _set, !val(ds_map_find_value(_dm, _set + "_All_Off")) + val(ds_map_find_value(_dm, _set + "_All_On")));
    }
    _count1 = val(ds_map_find_value(dm, "_Theme_Count_Music"));
    for (var _i = 1; _i <= _count1; _i++)
    {
        var _theme = ds_map_find_value(dm, "_Theme_Music" + hex_str(_i));
        if (!is_undefined(_theme))
        {
            ds_map_set(other.dm_AudioCustom, _DK1 + _theme, !val(ds_map_find_value(_dm, _theme + "_All_Off")) + val(ds_map_find_value(_dm, _theme + "_All_On")));
        }
    }
    ds_map_set(other.dm_AudioCustom, _DK1 + "_ToggleAll", !val(ds_map_find_value(_dm, "_All_Off")) + val(ds_map_find_value(_dm, "_All_On")));
    ds_map_destroy(_dm);
    _dm = undefined;
}
