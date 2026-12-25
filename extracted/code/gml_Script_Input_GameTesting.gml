var _CTL = keyboard_check(vk_control);
var _SHF = keyboard_check(vk_shift);
var _ALT = keyboard_check(vk_alt);
var _CTL0 = _CTL && !_SHF && !_ALT;
var _SHF0 = !_CTL && _SHF && !_ALT;
var _ALT0 = !_CTL && !_SHF && _ALT;
var _HELD0 = _CTL && _SHF && _ALT;
if (GP_Other6_held && g.DevTools_state && g.DevDash_state && !g.app_paused && !global.pc.ogr)
{
    g.DevDash_state = 2;
}
else
{
    g.DevDash_state = sign(g.DevDash_state);
}
if (!_CTL && !_SHF && !_ALT)
{
    if (keyboard_check_pressed(ord("I")))
    {
        g.dev_invState = (g.dev_invState & 15) + 1;
        g.dev_invState *= (g.dev_invState < 3);
        g.dev_invState |= 2048;
        if (g.dev_invState & 255)
        {
            g.DevTools_state = 1;
        }
    }
    if (keyboard_check_pressed(ord("K")))
    {
        g.DevTools_state = 1;
        g.canDrawSprOutline = (g.canDrawSprOutline + 1) % 3;
    }
    if (keyboard_check_pressed(ord("J")))
    {
        g.DevTools_state = 1;
        g.canDraw_ogXY = !g.canDraw_ogXY;
    }
    if (keyboard_check_pressed(ord("L")))
    {
        g.DevTools_state = 1;
        g.can_draw_og_cam_outline = !g.can_draw_og_cam_outline;
    }
    if (keyboard_check_pressed(ord("H")))
    {
        g.DevTools_state = 1;
        g.can_draw_cs = !g.can_draw_cs;
    }
    if (keyboard_check_pressed(ord("R")))
    {
        g.DevTools_state = 1;
        g.can_draw_hb = !g.can_draw_hb;
    }
    if (keyboard_check_pressed(ord("Z")))
    {
        g.DevTools_state = 1;
        g.can_show_t_solid = !g.can_show_t_solid;
    }
    if (keyboard_check_pressed(ord("E")))
    {
        g.DevTools_state = 1;
        g.can_draw_Exit_hb = !g.can_draw_Exit_hb;
    }
    if (keyboard_check_pressed(ord("U")))
    {
        g.DevTools_state = 1;
        g.can_show_debug_overlay = !g.can_show_debug_overlay;
        show_debug_overlay(g.can_show_debug_overlay);
        save_game_pref();
    }
    if (keyboard_check_pressed(ord("V")))
    {
        g.DevTools_state = 1;
        g.can_draw_hp = !g.can_draw_hp;
    }
}
