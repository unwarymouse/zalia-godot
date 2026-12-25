if (!hspd)
{
    hspd = (hspd + hspd_grav) & 255;
    return 0;
}
var _hspd_sub_CARRY = 0;
if (hspd & 15)
{
    hspd_sub += ((hspd & 15) << 4);
    _hspd_sub_CARRY = hspd_sub > 255;
    hspd_sub &= 255;
}
var _HSPD = hspd >> 4;
if (hspd & 128)
{
    _HSPD |= 240;
}
var _X_CHANGE = (_HSPD + _hspd_sub_CARRY) & 255;
_X_CHANGE -= ((_X_CHANGE & 128) << 1);
if (_X_CHANGE != 0)
{
    set_xy(id, x + _X_CHANGE, y);
    x_change += _X_CHANGE;
}
var _HSPD_PREV = hspd;
hspd = (hspd + hspd_grav) & 255;
if (abs(hspd_grav))
{
    if (hspd_grav < 0 && _HSPD_PREV & 128)
    {
        hspd = clamp(hspd, 128, 255);
    }
    if (hspd_grav > 0 && _HSPD_PREV < 128)
    {
        hspd = clamp(hspd, 0, 127);
    }
}
return (_HSPD + _hspd_sub_CARRY) > 255;
