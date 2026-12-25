SwordHB_collidable = 0;
var _bits = 0;
if (behavior == global.pc.behavior_STAB_STAND)
{
    _bits |= 1;
}
if (behavior == global.pc.behavior_STAB_CROUCH)
{
    _bits |= 2;
}
if (behavior == global.pc.behavior_STAB_DOWN)
{
    _bits |= 4;
}
if (behavior == global.pc.behavior_STAB_UP)
{
    _bits |= 8;
}
if (id == global.pc)
{
    attack_bits = _bits;
}
if (!_bits)
{
    exit;
}
var _xOff = 0;
if (_bits & 1)
{
    _xOff = 4 + (20 * xScale);
}
else if (_bits & 2)
{
    _xOff = 4 + (20 * xScale);
}
else if (_bits & 4)
{
    _xOff = 8;
}
else if (xScale)
{
    _xOff = 12;
}
else
{
    _xOff = 0;
}
var _yOff = 0;
if (_bits & 1)
{
    _yOff = 0;
}
else if (_bits & 2)
{
    _yOff = 16;
}
else if (_bits & 4)
{
    _yOff = 33;
}
else
{
    _yOff = -4;
}
if (id == global.pc && is_cucco && _bits & 6)
{
    _yOff -= 16;
}
SwordHB_x_base = (view_xl_dist_og + _xOff) & 255;
SwordHB_y_base = yt + _yOff;
SwordHB_collidable = inRange(xl + _xOff, viewXL(), viewXR() - 1);
