if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_ocs)
{
    exit;
}
if (!is_undefined(ocs_draw_y[0]))
{
    var _h = 16;
    draw_set_colour(c_lime);
    for (var i = 0; i < array_length_1d(ocs_draw_x); i++)
    {
        var _x = ocs_draw_x[i];
        var _y = y - (_h >> 1);
        draw_line(_x, _y, _x, _y + _h);
    }
    var _w = ww;
    for (var i = 0; i < array_length_1d(ocs_draw_y); i++)
    {
        var _x = xl;
        var _y = ocs_draw_y[i];
        draw_line(_x, _y, _x + _w, _y);
    }
}
ocs_draw_y[0] = undefined;
