if (doorway_spr)
{
    var _x = xl + sprite_get_xoffset(doorway_spr);
    var _y = yb - sprite_get_yoffset(doorway_spr);
    _y = (_y >> 2) << 2;
    _y += doorway_spr_yoff;
    draw_sprite_(doorway_spr, 0, _x, _y, palidx);
}
if (open && is_draw_open_exit)
{
    var _H = 32;
    var _x = xl;
    var _y = ((yb >> 3) - 1) << 3;
    _y -= _H;
    draw_sprite_(525, 0, _x, _y, -1, ww, _H, p.C_BLK1);
}
if (g.DevTools_state && g.can_draw_Exit_hb)
{
    var _COL;
    if (open)
    {
        _COL = p.C_GRN0;
    }
    else
    {
        _COL = p.C_RED0;
    }
    draw_rect_(_COL, drawX, drawY, ww, hh, 0.5);
}
