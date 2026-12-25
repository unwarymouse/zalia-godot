if (InputBack_pressed || (RandoOTHER_ITEMS_cursor == RandoOTHER_ITEMS_cursor_BACK && InputConfirm_pressed))
{
    aud_play_sound(get_audio_theme_track(BACK_SOUND_THEME1));
    RandoOTHER_state = RandoOTHER_state_MAIN;
    exit;
}
if (input_select_pressed)
{
    RandoOTHER_ITEMS_cursor += 1;
    RandoOTHER_ITEMS_cursor += RandoOTHER_ITEMS_cursor_COUNT;
    RandoOTHER_ITEMS_cursor %= RandoOTHER_ITEMS_cursor_COUNT;
    aud_play_sound(get_audio_theme_track(CURSOR_SOUND_THEME2));
    exit;
}
switch (RandoOTHER_ITEMS_cursor)
{
    case RandoOTHER_ITEMS_cursor_ITEM:
        if (InputConfirm_pressed || Input.pressedV)
        {
            var _DIR = sign_(input_up_pressed);
            switch (RandoOTHER_ITEMS_item_cursor)
            {
                default:
                    ds_grid_set(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor, 2, !ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor, 2));
                    aud_play_sound(Audio.SND_TYPE_CHR2);
                    break;
                case RandoOTHER_ITEMS_item_cursor_DOLLS:
                    var _MAX = 3 + (ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor_QUEST, 2) == 1);
                    var _val = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_DOLLS, 2);
                    _val = clamp(_val + _DIR, 0, _MAX);
                    ds_grid_set(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_DOLLS, 2, _val);
                    aud_play_sound(Audio.SND_TYPE_CHR2);
                    break;
                case RandoOTHER_ITEMS_item_cursor_HEART:
                    var _val = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_HEART, 2);
                    _val = clamp(_val + _DIR, RandoContainerHP_MIN, RandoContainerHP_MAX);
                    ds_grid_set(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_HEART, 2, _val);
                    aud_play_sound(Audio.SND_TYPE_CHR2);
                    break;
                case RandoOTHER_ITEMS_item_cursor_MAGIC:
                    var _val = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_MAGIC, 2);
                    _val = clamp(_val + _DIR, RandoContainerMP_MIN, RandoContainerMP_MAX);
                    ds_grid_set(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_MAGIC, 2, _val);
                    aud_play_sound(Audio.SND_TYPE_CHR2);
                    break;
            }
        }
        else if (Input.pressedH)
        {
            RandoOTHER_ITEMS_item_cursor += sign_(input_right_pressed);
            RandoOTHER_ITEMS_item_cursor += RandoOTHER_ITEMS_item_cursor_COUNT;
            RandoOTHER_ITEMS_item_cursor %= RandoOTHER_ITEMS_item_cursor_COUNT;
            aud_play_sound(get_audio_theme_track(CURSOR_SOUND_THEME2));
        }
        break;
    case RandoOTHER_ITEMS_cursor_BACK:
        if (InputConfirm_pressed)
        {
            aud_play_sound(get_audio_theme_track(BACK_SOUND_THEME1));
            RandoOTHER_state = RandoOTHER_state_MAIN;
        }
        break;
}
