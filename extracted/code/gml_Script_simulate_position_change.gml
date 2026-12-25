var _SPEED = argument0 & 255;
var _CARRY = (((_SPEED & 15) << 4) + argument1) > 255;
if (_SPEED & 128)
{
    _SPEED = (_SPEED >> 4) | 240;
}
else
{
    _SPEED = _SPEED >> 4;
}
return byte_to_int((_SPEED + _CARRY) & 255);
