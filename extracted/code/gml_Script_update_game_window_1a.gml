switch (g.MouseCursor_HideVer)
{
    default:
        window_set_cursor(cr_default);
        break;
    case 1:
        window_set_cursor(cr_none);
        break;
    case 2:
        if (window_get_fullscreen())
        {
            window_set_cursor(cr_none);
        }
        else
        {
            window_set_cursor(cr_default);
        }
        break;
}
if (!window_get_fullscreen())
{
    var _WINDOW_W = window_get_width();
    var _WINDOW_H = window_get_height();
    if (g.Fullscreen_toggled || g.WindowScale_changed)
    {
        if ((window_get_x() + (_WINDOW_W >> 1)) != g.window_center_x || (window_get_y() + (_WINDOW_H >> 1)) != g.window_center_y)
        {
            window_set_position_(g.window_center_x - (_WINDOW_W >> 1), g.window_center_y - (_WINDOW_H >> 1));
        }
    }
    else if (g.window_center_x != (window_get_x() + (_WINDOW_W >> 1)) || g.window_center_y != (window_get_y() + (_WINDOW_H >> 1)))
    {
        g.window_center_x = window_get_x() + (_WINDOW_W >> 1);
        g.window_center_y = window_get_y() + (_WINDOW_H >> 1);
    }
}
if (g.Fullscreen_toggled || g.WindowScale_changed)
{
    g.Fullscreen_toggled = 0;
    g.WindowScale_changed = 0;
    exit;
}
var _will_toggle_fullscreen = 0;
if (Input.keypressed_prev == 0 && (keyboard_check_pressed(g.Fullscreen_KEY) || (keyboard_check_pressed(vk_escape) && window_get_fullscreen())))
{
    if (keyboard_check_pressed(vk_escape))
    {
        if (!g.app_paused && g.gui_state != g.gui_state_OPTIONS && g.gui_state != g.gui_state_QUIT_APP && g.gui_state != g.gui_state_EDIT_PAL && g.gui_state != g.gui_state_GEE && Dev_RmWarper.state == Dev_RmWarper.STATE_IDLE)
        {
            _will_toggle_fullscreen = 1;
        }
    }
    else
    {
        _will_toggle_fullscreen = 1;
    }
}
if (!_will_toggle_fullscreen)
{
    if (g.gui_state == g.gui_state_OPTIONS && global.OPTIONS_MENU.menu_state == global.OPTIONS_MENU.menu_state_MAIN && global.OPTIONS_MENU.MainOption == global.OPTIONS_MENU.MainOption_FULLSCREEN && !abs(bit_dir(gui_tmr_cursor_v())))
    {
        if (Input.Jump_pressed || Input.Pause_pressed || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space) || abs(bit_dir(gui_tmr_cursor_h())))
        {
            _will_toggle_fullscreen = 1;
        }
    }
}
if (_will_toggle_fullscreen)
{
    g.Fullscreen_toggled = 1;
    window_set_fullscreen(!window_get_fullscreen());
    if (!window_get_fullscreen())
    {
        g.WindowScale_changed = window_set_scale(g.WindowScale_scale);
    }
    save_game_pref();
}
if (!_will_toggle_fullscreen)
{
    var _SCALE_DIR = 0;
    if (keyboard_check(vk_control) && keyboard_check_pressed(g.WindowScale_KEY))
    {
        _SCALE_DIR = sign_(!keyboard_check(vk_shift));
    }
    else if (g.gui_state == g.gui_state_OPTIONS && global.OPTIONS_MENU.menu_state == global.OPTIONS_MENU.menu_state_MAIN && global.OPTIONS_MENU.MainOption == global.OPTIONS_MENU.MainOption_APP_SCALE && !abs(bit_dir(gui_tmr_cursor_v())))
    {
        _SCALE_DIR = bit_dir(gui_tmr_cursor_h());
    }
    if (_SCALE_DIR != 0)
    {
        if (window_set_scale(window_get_scale() + _SCALE_DIR))
        {
            g.WindowScale_changed = 1;
            window_set_fullscreen(false);
            save_game_pref();
        }
    }
}
