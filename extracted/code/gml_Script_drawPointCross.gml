var _X = argument[0];
var _Y = argument[1];
var _CROSS_COL = 65280;
if (argument_count > 2)
{
    _CROSS_COL = argument[2];
}
var _POINT_COL = 8388736;
if (argument_count > 3)
{
    _POINT_COL = argument[3];
}
draw_set_colour(_CROSS_COL);
draw_line(_X, _Y - 3, _X, _Y + 2);
draw_line(_X - 3, _Y, _X + 2, _Y);
draw_set_colour(_POINT_COL);
draw_point(_X, _Y);
