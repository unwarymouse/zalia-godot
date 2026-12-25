GO_update_cam_vars();
if (g.counter1 & 31)
{
    exit;
}
var _UIDX = avail_uidx_goc(4);
if (_UIDX == -1)
{
    exit;
}
var _IDX = rand() & 7;
var _DIR = -1;
if (_IDX & 1)
{
    _DIR = 1;
}
if (ver == 2)
{
    _DIR = -PlatformRaft.hspd_dir;
}
var _XL = viewXC() + (viewW_() * -_DIR);
_XL += (4 * _DIR);
_XL -= 8;
var _YT = global.pc.yt + ds_list_find_value(dl_YOFF, _IDX) + 1;
g.go_mgr.uIdxSwap_goc = _UIDX;
with (GOC1_create(_XL, _YT, _DIR, projectile, projectile_ver))
{
    is_from_spawner = 1;
    GO_depth_init(ds_list_find_value(g.dl_TILE_DEPTHS, ds_list_size(g.dl_TILE_DEPTHS) - 1) - 1);
    hspd = (16 * facing_dir) & 255;
}
