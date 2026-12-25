with (g.QUIT_APP_MENU)
{
    switch (sub_state)
    {
        case sub_state_IDLE_CLOSED:
            will_go_to_continuesave = 0;
            if (timer)
            {
                timer--;
                break;
            }
            if (g.gui_state != g.gui_state_QUIT_APP)
            {
                if (room == rmB_Title || room == rmB_FileSelect || (g.room_type == "A" && isVal(g.gui_state, g.gui_state_NONE, g.gui_state_PAUSE, g.gui_state_LEVEL_UP, g.gui_state_DIALOGUE1, g.gui_state_DIALOGUE2, g.gui_state_DIALOGUE3)))
                {
                    var _qual = Input.GP_Other5_held && Input.GP_Other6_held && Input.GP_Magic_held;
                    if (!_qual && keyboard_check_pressed(vk_escape) && !g.Fullscreen_toggled)
                    {
                        _qual = 1;
                    }
                    if (_qual)
                    {
                        if (room == rmB_Title || room == rmB_FileSelect)
                        {
                            game_end();
                            return 1;
                        }
                        else
                        {
                            QuitAppMenu_trigger_open();
                        }
                    }
                }
                return 0;
            }
            break;
        case sub_state_OPENING1:
            if (timer)
            {
                timer--;
                break;
            }
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
            timer = 2;
            sub_state = sub_state_OPENING_ANIM;
            break;
        case sub_state_OPENING_ANIM:
            if (timer)
            {
                timer--;
                break;
            }
            QuitAppMenu_udp();
            anim_frame++;
            if (anim_frame == ANIM_FRAMES_DEF)
            {
                timer = 0;
                sub_state = sub_state_OPEN1;
            }
            break;
        case sub_state_OPEN1:
            if (timer)
            {
                timer--;
                break;
            }
            QuitAppMenu_udp();
            var _CONFIRM = Input.Pause_pressed;
            var _CANCEL = Input.GP_Other1_pressed || keyboard_check_pressed(vk_escape);
            if (_CONFIRM || _CANCEL)
            {
                if (_CONFIRM && cursor_option)
                {
                    if (room == rmB_Title || room == rmB_FileSelect)
                    {
                        game_end();
                    }
                    else
                    {
                        anim_frame = 0;
                        cnt_draw_rows = 0;
                        cursor_option = 0;
                        with (global.OPTIONS_MENU)
                        {
                            sub_state = sub_state_IDLE_CLOSED;
                        }
                        with (global.OPTIONS_MENU)
                        {
                            gui_state_backup = 0;
                        }
                        gui_state_backup = 0;
                        g.gui_state = g.gui_state_NONE;
                        timer = 0;
                        sub_state = sub_state_IDLE_CLOSED;
                        global.pc.state = global.pc.state_DEAD;
                        global.pc.can_draw_self = 0;
                        var _val = ds_map_find_value(global.dm_save_file_settings, "_ForceQuitPenalty");
                        if (is_undefined(_val) || _val)
                        {
                            f.xp = round(f.xp * g.mod_Gameover_XP_PENALTY);
                            f.xp = clamp(f.xp, 0, 9999);
                        }
                        f.death_count += lives;
                        lives = 0;
                        Audio.mus_rm_body = 0;
                        will_go_to_continuesave = 1;
                    }
                }
                timer = 0;
                sub_state = sub_state_CLOSING1;
                break;
            }
            if (abs(bit_dir(gui_tmr_cursor_v())) || Input.Magic_pressed)
            {
                cursor_option ^= 1;
                aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
                break;
            }
            break;
        case sub_state_CLOSING1:
            if (timer)
            {
                timer--;
                break;
            }
            QuitAppMenu_udp();
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
            timer = 0;
            sub_state = sub_state_CLOSING_ANIM;
            break;
        case sub_state_CLOSING_ANIM:
            if (timer)
            {
                timer--;
                break;
            }
            if (anim_frame)
            {
                QuitAppMenu_udp();
            }
            else
            {
                timer = 0;
                sub_state = sub_state_CLOSING3;
            }
            anim_frame--;
            break;
        case sub_state_CLOSING3:
            if (timer)
            {
                timer--;
                break;
            }
            anim_frame = 0;
            cnt_draw_rows = 0;
            cursor_option = 0;
            g.gui_state = g.gui_state_NONE;
            if (will_go_to_continuesave)
            {
                room_goto_(7);
            }
            will_go_to_continuesave = 0;
            timer = 0;
            sub_state = sub_state_IDLE_CLOSED;
            break;
    }
}
return 1;
