if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
var _cs_COPY = cs;
GO_update_cs();
GOB_update_2();
var _HSPD = hspd;
hspd = (hspd << is_facing_pc(id)) & 255;
updateX();
hspd = _HSPD;
var _C1a = (global.pc.yt + 16) >= yt;
var _C1b = (global.pc.yt - 8) >= yt && ver == 2;
var _C2a = _cs_COPY & 4 && !(cs & 4);
var _C2b = !(_cs_COPY & 4) && !(cs & 4);
var _C3a = xl < cam_xl_min() || xr > cam_xr_max();
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
else if (_C2b || (_C2a && _C1b))
{
    updateY2(32, 3);
}
if (cs & 3 || (_C2a && !_C1b) || _C3a)
{
    facing_dir = -facing_dir;
    hspd = byte_negate(hspd);
    updateX();
    updateX();
}
else if (_C1a && !timer && cs & 4)
{
    facing_dir = dir_to_pc(id);
    hspd = (8 * facing_dir) & 255;
    timer = 160;
}
