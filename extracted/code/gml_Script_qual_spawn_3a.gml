if ((g.view_lock & 15) == 15)
{
    return 0;
}
var _XC = argument[0] + argument[1];
var _YC = argument[2] + argument[3];
var _RX = viewXL() - argument[1];
var _RY = viewYT() - argument[3];
var _RW = viewW() + (argument[1] << 1);
var _RH = viewH() + (argument[3] << 1);
if (argument_count > 4 && argument[4] == 1)
{
    _RX -= g.SPAWN_DIST2_X;
    _RW += (g.SPAWN_DIST2_X << 1);
    _RY -= g.SPAWN_DIST2_Y;
    _RH += (g.SPAWN_DIST2_Y << 1);
}
if (pointInRect(_XC, _YC, _RX, _RY, _RW, _RH) || !pointInRect(_XC, _YC, _RX - g.SPAWN_DIST1_X, _RY - g.SPAWN_DIST1_Y, _RW + (g.SPAWN_DIST1_X << 1), _RH + (g.SPAWN_DIST1_Y << 1)))
{
    return 0;
}
var _QUADRANT = 0;
if (_XC >= (_RX + _RW))
{
    _QUADRANT |= 1;
}
else if (_XC <= _RX)
{
    _QUADRANT |= 2;
}
if (_YC >= (_RY + _RH))
{
    _QUADRANT |= 4;
}
else if (_YC <= _RY)
{
    _QUADRANT |= 8;
}
if (!_QUADRANT)
{
    return 0;
}
if (_QUADRANT & 1)
{
    if (g.view_dir_x && !(g.view_lock & 1))
    {
        var _CLM1 = (_RX + _RW) >> 3;
        var _CLM2 = (_RX + _RW + g.SPAWN_DIST1_X) >> 3;
        return inRange(_XC >> 3, _CLM1, _CLM2);
    }
}
else if (_QUADRANT & 2)
{
    if (!g.view_dir_x && !(g.view_lock & 2))
    {
        var _CLM1 = _RX >> 3;
        var _CLM2 = (_RX - g.SPAWN_DIST1_X) >> 3;
        return inRange(_XC >> 3, _CLM2, _CLM1);
    }
}
if (_QUADRANT & 4)
{
    if (g.view_dir_y && !(g.view_lock & 4))
    {
        var _ROW1 = (_RY + _RH) >> 3;
        var _ROW2 = (_RY + _RH + g.SPAWN_DIST1_Y) >> 3;
        return inRange(_YC >> 3, _ROW1, _ROW2);
    }
}
else if (_QUADRANT & 8)
{
    if (!g.view_dir_y && !(g.view_lock & 8))
    {
        var _ROW1 = _RY >> 3;
        var _ROW2 = (_RY - g.SPAWN_DIST1_Y) >> 3;
        return inRange(_YC >> 3, _ROW2, _ROW1);
    }
}
return 0;
