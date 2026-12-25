xScale = dir_to_pc_(id);
var _ocs = 0;
if ((x - 8) < viewXL())
{
    _ocs |= 8;
}
if ((x + 8) >= viewXR())
{
    _ocs |= 1;
}
if (_ocs && !ogr)
{
    ds_list_set(g.dl_RandomOG, 2, 3);
    ShadowBoss_update_1a();
}
var _HSPD_DIR = 1 + sign(hspd & 128);
if (!_ocs || ((_ocs >> 3) + 1) != _HSPD_DIR)
{
    updateX();
}
updateY2(GRAV_ADD, TERMINAL_VELOCITY);
