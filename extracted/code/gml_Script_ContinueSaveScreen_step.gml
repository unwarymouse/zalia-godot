if (timer)
{
    timer--;
}
switch (state)
{
    case state_DELAY1:
        if (timer)
        {
            break;
        }
        if (counter >= READY_CUE)
        {
            state = state_IDLE;
        }
        break;
    case state_IDLE:
        if (timer)
        {
            break;
        }
        var _cursor_dir = 0;
        switch (global.GUI_NAV1_VER)
        {
            default:
                _cursor_dir = Input.Magic_pressed;
                break;
            case 2:
                _cursor_dir = bit_dir(gui_tmr_cursor_v());
                if (_cursor_dir == 0)
                {
                    _cursor_dir = sign(Input.Magic_pressed);
                }
                break;
        }
        if (_cursor_dir != 0)
        {
            Options_idx = (Options_idx + _cursor_dir + Options_COUNT) % Options_COUNT;
            aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
            break;
        }
        if (Input.Pause_pressed)
        {
            if (Options_idx == Option_SAVE)
            {
                file_save(f.file_num, 0);
                set_saved_value(f.file_num, "_XP", f.xp);
            }
            counter = Options_idx;
            aud_play_sound(get_audio_theme_track("_ItemDrop"));
            state = state_SELECTED;
        }
        break;
    case state_SELECTED:
        switch (Options_idx)
        {
            case Option_CONT:
                if (timer)
                {
                    break;
                }
                if (counter >= NEXT_LIFE_SCREEN_CUE)
                {
                    audio_group_stop_all(1);
                    room_goto_(5);
                    exit;
                }
                break;
            case Option_SAVE:
                if (timer)
                {
                    break;
                }
                if (counter >= TITLE_SCREEN_CUE1)
                {
                    goto_title_rm();
                }
                if ((counter & 7) == 4)
                {
                    SaveFlash_count++;
                }
                break;
            case Option_QUIT:
                if (timer)
                {
                    break;
                }
                if (counter >= TITLE_SCREEN_CUE2)
                {
                    goto_title_rm();
                }
                break;
        }
        break;
}
counter++;
