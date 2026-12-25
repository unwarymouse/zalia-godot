GO_update_cam_vars();
counter = (counter + 1) & 255;
if (counter & 31)
{
    exit;
}
var _UIDX = avail_uidx_goc(32);
if (_UIDX == -1)
{
    exit;
}
var _XL = viewXL() + irandom(viewW());
_XL += (96 * sign(global.pc.x_change));
_XL = round8(_XL);
var _YT = viewYB() - 8;
g.go_mgr.uIdxSwap_goc = _UIDX;
with (GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver))
{
    is_from_spawner = 1;
    var _Y1 = viewYB() - hh_;
    var _Y2 = viewYT() + hh_;
    var _Y = _Y1;
    if ((other.SpawnDir_OPTIONS & 12) == 12)
    {
        _Y = choose(_Y1, _Y2);
    }
    else if (other.SpawnDir_OPTIONS & 4)
    {
        _Y = _Y1;
    }
    else
    {
        _Y = _Y2;
    }
    set_xy(id, x, _Y);
    if (_Y == _Y2)
    {
        vspd = abs8b(vspd);
    }
}
