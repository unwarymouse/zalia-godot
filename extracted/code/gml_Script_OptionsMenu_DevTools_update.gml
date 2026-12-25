var _InputConfirm_pressed = a_button_pressed || start_button_pressed;
var _InputConfirm_pressed2 = _InputConfirm_pressed || Input.pressedH;
var _SOUND1 = CURSOR_SOUND1;
var _SOUND2 = CONFIRM_SOUND1;
if (!timer)
{
    if (Backout_requested || (DevTools_cursor == 18 && _InputConfirm_pressed))
    {
        aud_play_sound(BACK_SOUND1);
        timer = DURATION1;
        menu_state = menu_state_MAIN;
        exit;
    }
}
if (!timer2)
{
    if (select_button_pressed || Input.pressedV)
    {
        var _DIR = sign_(select_button_pressed || Input.Down_pressed);
        for (var _i = 0; _i < 19; _i++)
        {
            DevTools_cursor += _DIR;
            DevTools_cursor += 19;
            DevTools_cursor %= 19;
            if (OptionsMenu_option_is_avail(menu_state_DEV_TOOLS, DevTools_cursor))
            {
                aud_play_sound(_SOUND1);
                break;
            }
        }
        timer2 = DURATION2;
        exit;
    }
}
switch (DevTools_cursor)
{
    case 0:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.DevTools_state = !g.DevTools_state;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 1:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed)
        {
            g.DevTools_state = 0;
            g.can_show_debug_overlay = 0;
            show_debug_overlay(g.can_show_debug_overlay);
            g.can_draw_hb = 0;
            g.can_draw_cs = 0;
            g.canDraw_ogXY = 0;
            g.can_draw_ocs = 0;
            g.can_draw_og_cam_outline = 0;
            g.can_draw_hp = 0;
            g.canDrawSprOutline = 0;
            global.App_frame_count_can_draw = 0;
            global.App_frame_count_unpaused_can_draw = 0;
            global.Room_frame_count_can_draw = 0;
            g.all_bg_black_only = 0;
            g.can_draw_Exit_hb = 0;
            g.can_show_t_solid = 0;
            g.can_show_t_unique = 0;
            g.dev_DungeonMapShowAll = 0;
            if (g.dungeon_num)
            {
                DungeonMapVisible_refresh(g.dungeon_num);
            }
            g.use_StabToCheat = 0;
            g.DevDash_state = 0;
            g.dev_invState = 0;
            save_game_pref();
            aud_play_sound(_SOUND2);
            aud_play_sound(get_audio_theme_track("_BlockBreak"));
            timer = DURATION1;
        }
        break;
    case 2:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_show_debug_overlay = !g.can_show_debug_overlay;
            save_game_pref();
            show_debug_overlay(g.can_show_debug_overlay);
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 3:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_draw_hb = !g.can_draw_hb;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 4:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_draw_cs = !g.can_draw_cs;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 5:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.canDraw_ogXY = !g.canDraw_ogXY;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 6:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_draw_og_cam_outline = !g.can_draw_og_cam_outline;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 7:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_draw_hp = !g.can_draw_hp;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 8:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            var _DIR = sign_(Input.Right_pressed || _InputConfirm_pressed);
            var _COUNT = 3;
            g.canDrawSprOutline += _DIR;
            g.canDrawSprOutline += _COUNT;
            g.canDrawSprOutline %= _COUNT;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 9:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            global.App_frame_count_can_draw = !global.App_frame_count_can_draw;
            global.App_frame_count_unpaused_can_draw = !global.App_frame_count_unpaused_can_draw;
            global.Room_frame_count_can_draw = !global.Room_frame_count_can_draw;
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 10:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_draw_Exit_hb = !g.can_draw_Exit_hb;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 11:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_show_t_solid = !g.can_show_t_solid;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 12:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.can_show_t_unique = !g.can_show_t_unique;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 13:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.dev_DungeonMapShowAll = !g.dev_DungeonMapShowAll;
            if (g.dungeon_num)
            {
                DungeonMapVisible_refresh(g.dungeon_num);
            }
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 14:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.use_StabToCheat = !g.use_StabToCheat;
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 15:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            g.DevDash_state = !sign(g.DevDash_state);
            save_game_pref();
            aud_play_sound(_SOUND2);
            timer = DURATION1;
        }
        break;
    case 16:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            anim_frame = 0;
            draw_rows_count = 0;
            g.gui_state = g.gui_state_NONE;
            with (PaletteEditor)
            {
                PaletteEditor_initiate_bgr_edit_mode();
            }
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
            timer = 0;
            sub_state = sub_state_IDLE_CLOSED;
            exit;
        }
        break;
    case 17:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed2)
        {
            anim_frame = 0;
            draw_rows_count = 0;
            g.gui_state = g.gui_state_NONE;
            with (PaletteEditor)
            {
                PaletteEditor_initiate_pal_edit_mode();
            }
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
            timer = 0;
            sub_state = sub_state_IDLE_CLOSED;
            exit;
        }
        break;
    case 18:
        if (timer)
        {
            break;
        }
        if (_InputConfirm_pressed)
        {
            aud_play_sound(BACK_SOUND1);
            timer = DURATION1;
            menu_state = menu_state_MAIN;
        }
        break;
}
