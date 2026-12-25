var _DEBUG1 = g.can_draw_ocs && g.DevTools_state;
ocs = 0;
var _x = 0;
var _xOff = 0;
for (var _i = 0; _i < 3; _i++)
{
    switch (_i)
    {
        case 0:
            _xOff = ww_;
            break;
        case 1:
            _xOff = 8 >> (ww == 8);
            break;
        case 2:
            _xOff = 0;
            break;
    }
    _x = (x - ww_) + _xOff;
    if (_x >= viewXR() || _x <= viewXL())
    {
        ocs |= (4 << _i);
    }
    if (_DEBUG1)
    {
        db_GO_update_cam_vars("x", 2 - _i, _x);
    }
    _x = (x + ww_) - _xOff;
    if (_x >= viewXR() || _x <= viewXL())
    {
        ocs |= (4 >> _i);
    }
    if (_DEBUG1)
    {
        db_GO_update_cam_vars("x", 2 + _i, _x);
    }
}
var _YT = viewYT() - 8;
var _YB = viewYB() + 8;
if ((y - hh_) >= _YB || (y - hh_) < _YT)
{
    ocs |= 128;
}
if ((y + hh_) <= _YT || (y + hh_) > _YB)
{
    ocs |= 32;
}
if (y < _YT || y > _YB)
{
    ocs |= 64;
}
if (_DEBUG1)
{
    db_GO_update_cam_vars("y", 0, y - hh_);
    db_GO_update_cam_vars("y", 1, y);
    db_GO_update_cam_vars("y", 2, y + hh_);
}
