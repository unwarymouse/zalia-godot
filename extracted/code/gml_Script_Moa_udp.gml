can_draw_self = 1;
if (g.counter1 & 16)
{
    yScale = 1;
}
else
{
    yScale = -1;
}
if (hspd < 128)
{
    xScale = 1;
    sprL = 207;
    sprR = 206;
}
else
{
    xScale = -1;
    sprL = 206;
    sprR = 207;
}
var _val = hspd;
if (hspd & 128)
{
    _val ^= 255;
}
_val = _val >> 2;
if (_val < 6)
{
    sprRXOff = -1;
    if (_val < 4)
    {
        sprRXOff = -2;
    }
    if (_val < 2)
    {
        sprRXOff = -3;
    }
}
else
{
    sprRXOff = 0;
}
if (ver == 3)
{
    can_draw_self = g.counter0 & 1;
}
