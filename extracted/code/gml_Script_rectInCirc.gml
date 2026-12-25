var _CX = argument0;
var _CY = argument1;
var _RAD = argument2;
var _RXL = argument3;
var _RYT = argument4;
var _RW = argument5;
var _RH = argument6;
var _rc = 0;
if (_CX >= _RXL)
{
    _rc += 1;
}
if (_CX >= (_RXL + _RW))
{
    _rc += 1;
}
if (_CY >= _RYT)
{
    _rc += 16;
}
if (_CY >= (_RYT + _RH))
{
    _rc += 16;
}
if (_rc == 17)
{
    return 1;
}
if (_rc & 17)
{
    return rectInRect(_CX - _RAD, _CY - _RAD, _RAD << 1, _RAD << 1, _RXL, _RYT, _RW, _RH);
}
var _X = _RXL;
var _Y = _RYT;
if (_rc & 2)
{
    _X += _RW;
}
if (_rc & 32)
{
    _Y += _RH;
}
return point_distance(_CX, _CY, _X, _Y) < _RAD;
