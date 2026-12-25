var _Input_CONFIRM = start_button_pressed || a_button_pressed;
var _Input_SubMenu_OPEN = right_input_pressed || a_button_pressed;
var _Input_SubMenu_CLOSE = left_input_pressed || Backout_requested;
var _Input_TOGGLE = start_button_pressed;
OptionsMenu_AudioCustom_refresh_indicator_states();
if (!timer)
{
    if (Input.Other2_pressed || keyboard_check_pressed(AudioCustom_PLAY_KEY))
    {
        if (AudioCustom_track_inst)
        {
            if (audio_is_playing(AudioCustom_track_inst))
            {
                audio_stop_sound(AudioCustom_track_inst);
            }
            AudioCustom_track_inst = 0;
            timer = DURATION1;
        }
        else if (ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2) && AudioCustom_cursor >= AudioCustom_Themes_IDX && AudioCustom_cursor <= (AudioCustom_Themes_IDX + val(ds_map_find_value(Audio.dm, "_Theme_Count_Music"))))
        {
            var _THEME = ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 0);
            var _SOUND = ds_map_find_value(Audio.dm, _THEME + "_Track" + "_Music" + hex_str(AudioCustom_cursor2 + 1));
            if (!is_undefined(_SOUND))
            {
                AudioCustom_track_inst = aud_play_sound(_SOUND, Audio.PRIORITY_TOP, 1, -1, _THEME);
                timer = DURATION1;
            }
        }
        exit;
    }
}
if (!timer2)
{
    if (select_button_pressed || Input.pressedV)
    {
        var _DIR = sign_(select_button_pressed || down_input_pressed);
        if (ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
        {
            var _COUNT;
            if (AudioCustom_cursor == AudioCustom_TOGGLE_SET)
            {
                _COUNT = Audio.AudioSets_COUNT;
            }
            else
            {
                _COUNT = val(ds_map_find_value(Audio.dm, ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 0) + "_Track" + "_Count" + "_Music"));
            }
            if (_COUNT > 1)
            {
                if (AudioCustom_track_inst && audio_is_playing(AudioCustom_track_inst))
                {
                    audio_stop_sound(AudioCustom_track_inst);
                }
                AudioCustom_track_inst = 0;
                AudioCustom_cursor2 += _DIR;
                AudioCustom_cursor2 += _COUNT;
                AudioCustom_cursor2 %= _COUNT;
            }
            aud_play_sound(CURSOR_SOUND1);
            timer2 = DURATION2;
        }
        else
        {
            var _COUNT = AudioCustom_COUNT;
            AudioCustom_cursor += _DIR;
            AudioCustom_cursor += _COUNT;
            AudioCustom_cursor %= _COUNT;
            aud_play_sound(CURSOR_SOUND1);
            AudioCustom_cursor2 = 0;
            ds_grid_set(dg_AudioCustom, AudioCustom_cursor, 2, 0);
            timer2 = DURATION2;
        }
        exit;
    }
}
if (!timer && Backout_requested && AudioCustom_cursor != AudioCustom_BACK && !ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
{
    aud_play_sound(BACK_SOUND1);
    timer = DURATION1;
    AudioCustom_cursor = AudioCustom_BACK;
    exit;
}
switch (AudioCustom_cursor)
{
    case AudioCustom_BACK:
        if (timer)
        {
            break;
        }
        if (_Input_CONFIRM || Backout_requested)
        {
            with (Audio)
            {
                audio_group_stop_all(1);
                var _MUSIC = val(ds_map_find_value(dm, rm_music_theme + audio_set), "_Default");
                if (_MUSIC)
                {
                    aud_play_sound(_MUSIC, PRIORITY_TOP, 1, -1, rm_music_theme);
                }
                can_play_mus_rm_body = 1;
                can_play_boss_music = other.can_play_boss_music_at_open_RandomCustom;
            }
            AudioCustom_cursor = 0;
            aud_play_sound(BACK_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_MAIN;
            exit;
        }
        break;
    case AudioCustom_TOGGLE_ALL:
        if (timer)
        {
            break;
        }
        if (_Input_TOGGLE)
        {
            with (Audio)
            {
                var _STATE = val(ds_map_find_value(other.dm_AudioCustom, "_Indicator_State_ToggleAll"));
                _STATE = _STATE < 2;
                ds_map_set(other.dm_AudioCustom, "_Indicator_State_ToggleAll", 2 * (_STATE == 1));
                var _count1 = val(ds_map_find_value(dm, "_Theme_Count_Music"));
                for (var _i = 1; _i <= _count1; _i++)
                {
                    var _theme = ds_map_find_value(dm, "_Theme_Music" + hex_str(_i));
                    var _count2 = val(ds_map_find_value(dm, _theme + "_Track" + "_Count" + "_Music"));
                    for (var _j = 1; _j <= _count2; _j++)
                    {
                        ds_map_set(dm_random_custom, _theme + hex_str(_j) + "_Qualified", _STATE);
                    }
                }
            }
            save_game_pref();
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
        }
        break;
    case AudioCustom_TOGGLE_SET:
        if (timer)
        {
            break;
        }
        if (ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
        {
            if (_Input_TOGGLE)
            {
                with (Audio)
                {
                    var _set1 = ds_list_find_value(dl_AUDIO_SETS, other.AudioCustom_cursor2);
                    var _STATE = val(ds_map_find_value(other.dm_AudioCustom, "_Indicator_State" + _set1));
                    _STATE = _STATE < 2;
                    ds_map_set(other.dm_AudioCustom, "_Indicator_State" + _set1, 2 * (_STATE == 1));
                    var _count1 = val(ds_map_find_value(dm, "_Theme_Count_Music"));
                    for (var _i = 1; _i <= _count1; _i++)
                    {
                        var _theme = ds_map_find_value(dm, "_Theme_Music" + hex_str(_i));
                        var _count2 = val(ds_map_find_value(dm, _theme + "_Track" + "_Count" + "_Music"));
                        for (var _j = 1; _j <= _count2; _j++)
                        {
                            var _set2 = val(ds_map_find_value(dm, _theme + "_Track" + "_Music" + hex_str(_j) + "_Set"));
                            if (_set1 == _set2)
                            {
                                ds_map_set(dm_random_custom, _theme + hex_str(_j) + "_Qualified", _STATE);
                            }
                        }
                    }
                }
                save_game_pref();
                aud_play_sound(CONFIRM_SOUND1);
                timer = DURATION1;
            }
            else if (_Input_SubMenu_CLOSE)
            {
                if (AudioCustom_track_inst && audio_is_playing(AudioCustom_track_inst))
                {
                    audio_stop_sound(AudioCustom_track_inst);
                }
                AudioCustom_track_inst = 0;
                aud_play_sound(CONFIRM_SOUND1);
                AudioCustom_cursor2 = 0;
                ds_grid_set(dg_AudioCustom, AudioCustom_cursor, 2, 0);
                timer = DURATION1;
            }
        }
        else if (_Input_SubMenu_OPEN)
        {
            aud_play_sound(CONFIRM_SOUND1);
            AudioCustom_cursor2 = 0;
            ds_grid_set(dg_AudioCustom, AudioCustom_cursor, 2, 1);
            timer = DURATION1;
        }
        break;
    default:
        if (timer)
        {
            break;
        }
        if (AudioCustom_cursor >= AudioCustom_Themes_IDX && AudioCustom_cursor <= (AudioCustom_Themes_IDX + val(ds_map_find_value(Audio.dm, "_Theme_Count_Music"))))
        {
            var _THEME = ds_map_find_value(Audio.dm, "_Theme_Music" + hex_str((AudioCustom_cursor - AudioCustom_Themes_IDX) + 1));
            if (ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
            {
                if (_Input_TOGGLE)
                {
                    if (!is_undefined(_THEME))
                    {
                        var _DK = _THEME + hex_str(AudioCustom_cursor2 + 1) + "_Qualified";
                        ds_map_set(Audio.dm_random_custom, _DK, !val(ds_map_find_value(Audio.dm_random_custom, _DK)));
                        save_game_pref();
                        aud_play_sound(CONFIRM_SOUND1);
                        timer = DURATION1;
                    }
                }
                else if (_Input_SubMenu_CLOSE && ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
                {
                    if (AudioCustom_track_inst && audio_is_playing(AudioCustom_track_inst))
                    {
                        audio_stop_sound(AudioCustom_track_inst);
                    }
                    AudioCustom_track_inst = 0;
                    aud_play_sound(CONFIRM_SOUND1);
                    AudioCustom_cursor2 = 0;
                    ds_grid_set(dg_AudioCustom, AudioCustom_cursor, 2, 0);
                    timer = DURATION1;
                }
            }
            else if (_Input_TOGGLE)
            {
                if (!is_undefined(_THEME))
                {
                    with (Audio)
                    {
                        var _STATE = val(ds_map_find_value(other.dm_AudioCustom, "_Indicator_State" + _THEME));
                        _STATE = _STATE < 2;
                        ds_map_set(other.dm_AudioCustom, "_Indicator_State" + _THEME, 2 * (_STATE == 1));
                        var _COUNT = val(ds_map_find_value(dm, _THEME + "_Track" + "_Count" + "_Music"));
                        for (var _i = 1; _i <= _COUNT; _i++)
                        {
                            ds_map_set(dm_random_custom, _THEME + hex_str(_i) + "_Qualified", _STATE);
                        }
                    }
                    save_game_pref();
                    aud_play_sound(CONFIRM_SOUND1);
                    timer = DURATION1;
                }
            }
            else if (_Input_SubMenu_OPEN && !ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 2))
            {
                aud_play_sound(CONFIRM_SOUND1);
                AudioCustom_cursor2 = 0;
                ds_grid_set(dg_AudioCustom, AudioCustom_cursor, 2, 1);
                timer = DURATION1;
            }
        }
        break;
}
