var _x = arena_xl + ww_ + irandom(arena_w - ww);
var _DIST = ww_ + global.pc.ww_;
_DIST += 20;
if (_DIST >= abs(_x - global.pc.x))
{
    if (abs(global.pc.x - arena_x) > ((arena_w >> 1) - _DIST))
    {
        _x = global.pc.x + (_DIST * sign_(global.pc.x < arena_x));
    }
    else
    {
        _x = global.pc.x + (_DIST * sign_(irandom(1)));
    }
}
set_xy(id, _x, y);
