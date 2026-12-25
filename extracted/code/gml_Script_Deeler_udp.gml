can_draw_self = 1;
Web_can_draw = 0;
if (g.counter1 & 8)
{
    xScale = -1;
}
else
{
    xScale = 1;
}
if (counter)
{
    yScale = 1;
}
else
{
    yScale = -1;
}
if (counter & 128)
{
    draw_yoff = drawYOff_DROPPED;
}
else
{
    draw_yoff = 0;
}
var _dist = yt - targetY_up;
if (counter < 128 && _dist)
{
    Web_can_draw = 1;
    var _separation = 255;
    while (_dist >= 0)
    {
        _separation = (_separation + 1) & 255;
        _dist -= 3;
    }
    var _Web_Y = targetY_up + 1;
    if (!(g.counter1 & 1))
    {
        _Web_Y += (_separation >> 1);
    }
    var _i = ds_list_size(dl_Web_y) - 1;
    while (_i >= 0)
    {
        ds_list_set(dl_Web_y, _i, _Web_Y + (_separation * _i));
        _i--;
    }
}
