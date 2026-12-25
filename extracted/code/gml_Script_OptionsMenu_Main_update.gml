if (!timer)
{
    var _CLOSE = Backout_requested;
    if (!_CLOSE && MainOption == MainOption_CLOSE)
    {
        _CLOSE = start_button_pressed;
        _CLOSE |= a_button_pressed;
        _CLOSE |= keyboard_check_pressed(vk_enter);
        _CLOSE |= keyboard_check_pressed(vk_space);
    }
    if (_CLOSE)
    {
        aud_play_sound(BACK_SOUND1);
        timer = DURATION1;
        sub_state = sub_state_CLOSING1;
        exit;
    }
}
var _InputConfirm_pressed = a_button_pressed;
_InputConfirm_pressed |= start_button_pressed;
var _InputConfirm_pressed2 = _InputConfirm_pressed;
_InputConfirm_pressed2 |= keyboard_check_pressed(vk_space);
_InputConfirm_pressed2 |= keyboard_check_pressed(vk_enter);
switch (MainOption)
{
    case MainOption_MUSIC_SET:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2 && Audio.audio_set == "_RandomCustom" && ds_list_find_index(Audio.dl_AUDIO_SETS, "_RandomCustom") != -1)
        {
            AudioCustom_cursor = 0;
            AudioCustom_cursor2 = 0;
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            can_play_boss_music_at_open_RandomCustom = Audio.can_play_boss_music;
            Audio.can_play_boss_music = 0;
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_AUDIO_CUSTOM;
            exit;
        }
        break;
    case MainOption_INPUT_CONFIG:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            InputConfigOption = InputConfigOption_RIGHT;
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_INPUT_CONFIG;
            exit;
        }
        break;
    case MainOption_DEV_TOOLS:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            DevTools_cursor = 0;
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_DEV_TOOLS;
            exit;
        }
        break;
    case MainOption_RANDO:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            var _COUNT0 = val(ds_map_find_value(dm_options, "Rando_Count"));
            for (Rando_cursor = 0; Rando_cursor < _COUNT0; Rando_cursor++)
            {
                if (OptionsMenu_option_is_avail(menu_state_RANDO, Rando_cursor))
                {
                    break;
                }
            }
            Rando_cursor = 0;
            Rando_state = Rando_state_MAIN;
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_RANDO;
            exit;
        }
        break;
    case MainOption_OTHER:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            Other_cursor = 0;
            Other_state = Other_state_MAIN;
            aud_play_sound(CONFIRM_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_OTHER;
            exit;
        }
        break;
    case MainOption_FORCE_GAMEOVER:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            with (QuitAppMenu)
            {
                QuitAppMenu_trigger_open();
            }
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
            timer = 0;
            sub_state = sub_state_IDLE_CLOSED;
            exit;
        }
        break;
}
var _VERTICAL = bit_dir(gui_tmr_cursor_v());
var _HORIZONTAL = bit_dir(gui_tmr_cursor_h());
if (!timer2)
{
    if (abs(_VERTICAL))
    {
        for (var _i = 0; _i < MainOption_COUNT; _i++)
        {
            MainOption += MainOption_COUNT;
            MainOption += _VERTICAL;
            MainOption %= MainOption_COUNT;
            if (MainOption == MainOption_CLOSE || OptionsMenu_option_is_avail(menu_state_MAIN, MainOption))
            {
                break;
            }
        }
        aud_play_sound(CURSOR_SOUND1);
        timer2 = DURATION2;
        exit;
    }
}
if (abs(_HORIZONTAL))
{
    switch (MainOption)
    {
        case MainOption_SND_VOL:
            if ((Audio.snd_vol + _HORIZONTAL) >= 0 && (Audio.snd_vol + _HORIZONTAL) <= 10)
            {
                Audio.snd_vol += _HORIZONTAL;
                save_game_pref();
                audio_group_set_gain(2, Audio.snd_vol / 10, 0);
                aud_play_sound(CURSOR_SOUND1);
                timer = DURATION0;
            }
            break;
        case MainOption_MUS_VOL:
            if ((Audio.mus_vol + _HORIZONTAL) >= 0 && (Audio.mus_vol + _HORIZONTAL) <= 10)
            {
                Audio.mus_vol += _HORIZONTAL;
                save_game_pref();
                audio_group_set_gain(1, Audio.mus_vol / 10, 0);
                aud_play_sound(CURSOR_SOUND1);
                timer = DURATION0;
            }
            break;
        case MainOption_MUSIC_SET:
            with (Audio)
            {
                var _SIZE = ds_list_size(dl_AUDIO_SETS);
                if (_SIZE > 1)
                {
                    var _dl_AUDIO_SETS_idx = max(0, ds_list_find_index(dl_AUDIO_SETS, audio_set));
                    var _dl_AUDIO_SETS_idx_PREV = _dl_AUDIO_SETS_idx;
                    _dl_AUDIO_SETS_idx += _SIZE;
                    _dl_AUDIO_SETS_idx += _HORIZONTAL;
                    _dl_AUDIO_SETS_idx = _dl_AUDIO_SETS_idx % _SIZE;
                    audio_set = string(ds_list_find_value(dl_AUDIO_SETS, _dl_AUDIO_SETS_idx));
                    save_game_pref();
                    aud_play_sound(other.CURSOR_SOUND1);
                    other.timer = other.DURATION0;
                    if (_dl_AUDIO_SETS_idx != _dl_AUDIO_SETS_idx_PREV && audio_is_playing(mus_rm_inst))
                    {
                        var _THEME = ds_map_find_value(dm_music_inst, string(mus_rm_inst) + "_Theme");
                        if (!is_undefined(_THEME))
                        {
                            var _BODY = get_audio_theme_track(_THEME);
                            if (_BODY)
                            {
                                var _mus_rm_inst_IS_INTRO = val(ds_map_find_value(dm, sound_get_name(mus_rm_inst) + "_Is" + "_Intro"));
                                var _INTRO = val(ds_map_find_value(dm, audio_get_name(_BODY) + "_Intro"));
                                if ((!_mus_rm_inst_IS_INTRO && !audio_is_playing(_BODY)) || (_mus_rm_inst_IS_INTRO && _INTRO && !audio_is_playing(_INTRO)))
                                {
                                    if (can_play_mus_rm_body || sound_get_name(_BODY) != sound_get_name(mus_rm_body))
                                    {
                                        var _new_track = _BODY;
                                        var _mus_rm_inst_percentage_played = 0;
                                        if (_mus_rm_inst_IS_INTRO)
                                        {
                                            if (_INTRO && !audio_is_playing(_INTRO))
                                            {
                                                _new_track = _INTRO;
                                                _mus_rm_inst_percentage_played = audio_sound_get_track_position(mus_rm_inst) / audio_sound_length(mus_rm_inst);
                                            }
                                        }
                                        else
                                        {
                                            _mus_rm_inst_percentage_played = audio_sound_get_track_position(mus_rm_inst) / audio_sound_length(mus_rm_inst);
                                        }
                                        var _LOOP = !_mus_rm_inst_IS_INTRO && _new_track != _INTRO && val(ds_map_find_value(dm_music_inst, string(mus_rm_inst) + "_Loop"));
                                        var _INST = aud_play_sound(_new_track, PRIORITY_TOP, _LOOP, -1, _THEME);
                                        if (_INST && _mus_rm_inst_percentage_played > 0)
                                        {
                                            audio_sound_set_track_position(_INST, audio_sound_length(_INST) * _mus_rm_inst_percentage_played);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    mus_rm_body = get_audio_theme_track(rm_music_theme);
                    mus_rm_intr = val(ds_map_find_value(dm, audio_get_name(mus_rm_body) + "_Intro"));
                }
            }
            break;
        case MainOption_PC_SPRITES:
            with (global.pc)
            {
                var _Skin_COUNT = val(ds_map_find_value(dm_skins, "_Set_Count"), 1);
                if (_Skin_COUNT > 1)
                {
                    var _Skin_IDX = val(ds_map_find_value(dm_skins, "_Current_Idx"));
                    if (_Skin_IDX >= 0 && _Skin_IDX < _Skin_COUNT)
                    {
                        _Skin_IDX += _Skin_COUNT;
                        _Skin_IDX += _HORIZONTAL;
                        _Skin_IDX = _Skin_IDX % _Skin_COUNT;
                        ds_map_set(dm_skins, "_Current_Idx", _Skin_IDX);
                        var _DK = val(ds_map_find_value(dm_skins, hex_str(_Skin_IDX) + "_Datakey"), "undefined");
                        Skin_image = val(ds_map_find_value(dm_skins, _DK + "_Sprite"), PCSkin_DEFAULT_SPRITE);
                        var _palette = get_pc_skin_palette(_Skin_IDX);
                        change_pal(strReplaceAt(p.pal_rm_curr, get_pal_pos(global.PI_PC1), string_length(_palette), _palette));
                        save_game_pref();
                        aud_play_sound(other.CURSOR_SOUND1);
                        other.timer = other.DURATION0;
                    }
                }
            }
            break;
        case MainOption_FULLSCREEN:
            break;
        case MainOption_APP_SCALE:
            break;
    }
}
