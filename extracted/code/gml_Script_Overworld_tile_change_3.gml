var _a = 0;
var _TILE_DATA = argument[_a++];
var _X = argument[_a++];
var _Y = argument[_a++];
var _DEPTH = argument[_a++];
var _CHANGE = argument[_a++];
var _SCALE_X = 1;
if (_TILE_DATA & 2147483648)
{
    _SCALE_X = -1;
}
if (!_SCALE_X)
{
    _X += global.OVERWORLD.T_SIZE;
}
var _SCALE_Y = 1;
if (_TILE_DATA & 1073741824)
{
    _SCALE_Y = -1;
}
if (!_SCALE_Y)
{
    _Y += global.OVERWORLD.T_SIZE;
}
var _tsrc = _TILE_DATA - 1;
_tsrc &= 1073741823;
_tsrc = abs(_tsrc);
var _TS;
switch ((_tsrc >> 8) & 255)
{
    default:
        _TS = 39;
        break;
    case 0:
        _TS = 40;
        break;
    case 1:
        _TS = 39;
        break;
    case 2:
        _TS = 41;
        break;
}
_tsrc &= 255;
var _TILE_ID = tile_change_3a(global.OVERWORLD.T_SIZE, _TS, _tsrc, _X, _Y, _DEPTH, _CHANGE);
if (tile_exists(_TILE_ID))
{
    tile_set_scale(_TILE_ID, _SCALE_X, _SCALE_Y);
}
