gui_window_can_draw = 1;
if (gui_state == gui_state_DIALOGUE1 || gui_state == gui_state_DIALOGUE2 || gui_state == gui_state_DIALOGUE3)
{
    with (DIALOGUE_WINDOW)
    {
        update_Dialogue();
    }
    exit;
}
switch (gui_state)
{
    case gui_state_NONE:
        if (f.xp >= f.xpNext)
        {
            gui_state = gui_state_LEVEL_UP;
        }
        else if (Input.Pause_pressed)
        {
            gui_state = gui_state_PAUSE;
            menu_state = 1;
            PAUSE_MENU.state = PAUSE_MENU.state_SPELL;
        }
        break;
    case gui_state_PAUSE:
        if (!(pc_lock & 512))
        {
            if (menu_state)
            {
                set_go_can_draw_self(0);
            }
            with (PAUSE_MENU)
            {
                PauseMenu_update();
            }
        }
        else
        {
            gui_state = gui_state_NONE;
            menu_state = 0;
        }
        break;
    case gui_state_LEVEL_UP:
        if (menu_state)
        {
            set_go_can_draw_self(0);
        }
        with (LEVEL_MENU)
        {
            update_LevelUp();
        }
        break;
}
