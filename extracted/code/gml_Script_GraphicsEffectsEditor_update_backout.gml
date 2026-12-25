if (pressed_backout || (argument[0] && pressed_confirm1))
{
    GraphicsEffectsEditor_reset_cursors(-1);
    if (menu_state == menu_focus_Main)
    {
        g.gui_state = g.gui_state_NONE;
        state = state_CLOSED;
    }
    if (argument_count > 1)
    {
        menu_state = argument[1];
    }
    else
    {
        menu_state = menu_focus_Main;
    }
    aud_play_sound(SOUND_BACK, -1, -1, SOUND_VOLUME);
    timer = DURATION1;
    return 1;
}
return 0;
