var _DIR = global.pc.hspd_dir;
if (argument0)
{
    _DIR = sign_(argument0 & 2);
}
var _X = viewXL() + ww_;
if (_DIR)
{
    _X = viewXR() - ww_ - 1;
}
_X += (SPAWN_YOFF <= (global.pc.yt & 255));
if (argument0)
{
    _X = viewXC() + ((viewW_() + 16) * _DIR);
}
var _Y = (global.pc.yt + hh_) - SPAWN_YOFF;
set_xy(id, _X, _Y);
facing_dir = dir_to_pc(id);
hspd = (HSPD * facing_dir) & 255;
vspd = 0;
vspd_change = VSPD_CHANGE;
