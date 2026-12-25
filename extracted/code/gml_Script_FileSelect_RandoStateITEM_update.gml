var _InputConfirm_pressed2 = InputConfirm_pressed || Input.pressedH;
if (InputBack_pressed || (RandoITEM_cursor == RandoITEM_BACK && InputConfirm_pressed))
{
    aud_play_sound(get_audio_theme_track(BACK_SOUND_THEME1));
    RandoState = RandoState_MAIN;
    exit;
}
if (input_select_pressed || Input.pressedV)
{
    _DIR = sign_(input_select_pressed || input_down_pressed);
    for (var _i = 0; _i < RandoITEM_COUNT; _i++)
    {
        RandoITEM_cursor = (RandoITEM_cursor + _DIR + RandoITEM_COUNT) % RandoITEM_COUNT;
        if (!ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2))
        {
            if (RandoITEM_cursor == RandoITEM_PBAG || RandoITEM_cursor == RandoITEM_KEYS || RandoITEM_cursor == RandoITEM_DARKROOM || RandoITEM_cursor == RandoITEM_OBSCURE_LOCS || RandoITEM_cursor == RandoITEM_HINTS || RandoITEM_cursor == RandoITEM_ZELDA_HINT)
            {
                continue;
            }
        }
        if (ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 2) >= 0)
        {
            break;
        }
    }
    aud_play_sound(get_audio_theme_track(CURSOR_SOUND_THEME2));
    exit;
}
var _DIR = sign_(!input_left_pressed);
switch (RandoITEM_cursor)
{
    case RandoITEM_OBSCURE_LOCS:
        if (_InputConfirm_pressed2)
        {
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_OBSCURE_LOCS, 2, !ds_grid_get(dg_RandoITEM_Options, RandoITEM_OBSCURE_LOCS, 2));
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_DARKROOM:
        if (_InputConfirm_pressed2)
        {
            ItemLocations_DARKROOM_DIFFICULTY -= g.Rando_DarkroomDiff_MIN;
            ItemLocations_DARKROOM_DIFFICULTY += g.Rando_DarkroomDiff_COUNT;
            ItemLocations_DARKROOM_DIFFICULTY += _DIR;
            ItemLocations_DARKROOM_DIFFICULTY %= g.Rando_DarkroomDiff_COUNT;
            ItemLocations_DARKROOM_DIFFICULTY += g.Rando_DarkroomDiff_MIN;
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_cursor, 2, ItemLocations_DARKROOM_DIFFICULTY);
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_HINTS:
        if (_InputConfirm_pressed2)
        {
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_HINTS, 2, !ds_grid_get(dg_RandoITEM_Options, RandoITEM_HINTS, 2));
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
            if (ds_grid_get(dg_RandoITEM_Options, RandoITEM_HINTS, 2) && ds_grid_get(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2) == 2 && ds_grid_get(dg_RandoITEM_Options, RandoITEM_KEYS, 2))
            {
                ds_grid_set(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2, 1);
            }
        }
        break;
    case RandoITEM_ZELDA_HINT:
        if (_InputConfirm_pressed2)
        {
            _val = ds_grid_get(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2);
            for (var _i = 0; _i < 4; _i++)
            {
                _val += 4;
                _val += _DIR;
                _val %= 4;
                if (!ds_grid_get(dg_RandoITEM_Options, RandoITEM_KEYS, 2) || _val != 2)
                {
                    break;
                }
            }
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2, _val);
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_LOCS:
        if (_InputConfirm_pressed2)
        {
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_cursor, 2, !ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 2));
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_PBAG:
        if (_InputConfirm_pressed2)
        {
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_cursor, 2, !ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 2));
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_KEYS:
        if (_InputConfirm_pressed2)
        {
            ds_grid_set(dg_RandoITEM_Options, RandoITEM_cursor, 2, !ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 2));
            if (ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 2) && ds_grid_get(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2) == 2)
            {
                ds_grid_set(dg_RandoITEM_Options, RandoITEM_ZELDA_HINT, 2, 1);
            }
            aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
        }
        break;
    case RandoITEM_BACK:
        if (InputConfirm_pressed)
        {
            aud_play_sound(get_audio_theme_track(BACK_SOUND_THEME1));
            RandoState = RandoState_MAIN;
        }
        break;
}
