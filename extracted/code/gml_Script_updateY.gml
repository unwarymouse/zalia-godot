if (!vspd)
{
    vspd = (vspd + vspd_grav) & 255;
    return 0;
}
var _vspd_sub_CARRY = 0;
if (vspd & 15)
{
    vspd_sub += ((vspd & 15) << 4);
    _vspd_sub_CARRY = vspd_sub > 255;
    vspd_sub &= 255;
}
var _VSPD = vspd >> 4;
if (vspd & 128)
{
    _VSPD |= 240;
}
var _Y_CHANGE = (_VSPD + _vspd_sub_CARRY) & 255;
_Y_CHANGE -= ((_Y_CHANGE & 128) << 1);
if (_Y_CHANGE != 0)
{
    set_xy(id, x, y + _Y_CHANGE);
    y_change += _Y_CHANGE;
}
var _VSPD_PREV = vspd;
vspd = (vspd + vspd_grav) & 255;
if (abs(vspd_grav))
{
    if (vspd_grav < 0 && _VSPD_PREV & 128)
    {
        vspd = clamp(vspd, 128, 255);
    }
    if (vspd_grav > 0 && _VSPD_PREV < 128)
    {
        vspd = clamp(vspd, 0, 127);
    }
}
return (_VSPD + _vspd_sub_CARRY) > 255;
