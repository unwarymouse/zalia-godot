var _AUDIO_COMBO_NUM = 14;
switch (RandoSEED_EDIT_state)
{
    default:
        if (InputBack_pressed || (RandoSEED_cursor == RandoSEED_BACK && InputConfirm_pressed))
        {
            aud_play_sound(get_audio_theme_track(BACK_SOUND_THEME1));
            RandoState = RandoState_MAIN;
            break;
        }
        if (input_select_pressed || Input.pressedV)
        {
            var _DIR = sign_(input_select_pressed || input_down_pressed);
            for (_i = 0; _i < RandoSEED_COUNT; _i++)
            {
                RandoSEED_cursor = (RandoSEED_cursor + _DIR + RandoSEED_COUNT) % RandoSEED_COUNT;
                if (ds_grid_get(dg_RandoSEED_Options, RandoSEED_cursor, 2) >= 0)
                {
                    break;
                }
            }
            aud_play_sound(get_audio_theme_track(CURSOR_SOUND_THEME2));
            break;
        }
        switch (RandoSEED_cursor)
        {
            case RandoSEED_EDIT:
                if (InputConfirm_pressed)
                {
                    RandoSEED_EDIT_state = 1;
                    RandoSeedChar_cursor = 0;
                    aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
                }
                break;
            case RandoSEED_NEW:
                if (InputConfirm_pressed)
                {
                    RandoSEED_cursor = RandoSEED_EDIT;
                    var _SEED = Rando_get_new_seed();
                    FileSelect_change_rando_seed(Register_file_num, _SEED);
                    aud_play_combo1(_AUDIO_COMBO_NUM);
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
        break;
    case 1:
        if (InputBack_pressed || input_start_pressed)
        {
            RandoSEED_EDIT_state = 0;
            aud_play_combo1(_AUDIO_COMBO_NUM);
            break;
        }
        if (input_select_pressed || Input.pressedH)
        {
            var _DIR = sign_(input_select_pressed || input_right_pressed);
            RandoSeedChar_cursor = (RandoSeedChar_cursor + _DIR + g.RandoSeedChar_COUNT) % g.RandoSeedChar_COUNT;
            aud_play_sound(get_audio_theme_track(CURSOR_SOUND_THEME2));
            break;
        }
        if (Input.pressedV)
        {
            var _DATAKEY1 = get_file_seed_dk(Register_file_num, 1);
            var _DATAKEY2 = get_file_seed_dk(Register_file_num, 2);
            var _seed = ds_map_find_value(dm_RandoSeeds, _DATAKEY1);
            if (!is_undefined(_seed))
            {
                var _COUNT1 = ds_list_size(g.dl_rando_seed_SPRITES);
                var _shift = g.RandoSeedChar_COUNT - 1 - RandoSeedChar_cursor;
                _shift = _shift << 2;
                var _char = (_seed >> _shift) & 15;
                _char = (_char + sign_(input_down_pressed) + _COUNT1) % _COUNT1;
                _seed &= ~(15 << _shift);
                _seed |= (_char << _shift);
                FileSelect_change_rando_seed(Register_file_num, _seed);
                aud_play_sound(get_audio_theme_track(CONFIRM_SOUND_THEME1));
            }
        }
        break;
}
