updateX();
updateY();
cs_off_idx = CS_OFF_IDX + 1;
GO_update_cs();
var _CSB = cs;
cs_off_idx = CS_OFF_IDX;
GO_update_cs();
var _CSA = cs;
if (_CSA & 4)
{
    solid_clip_correction(0);
    vspd = 0;
}
if (_CSA & 3 || (!(_CSB & 3) && ver == 2))
{
    var _VAL = (_CSA & 3 && _CSA & 2) || (!(_CSA & 3) && !hspd_dir);
    var _X = ((x >> 3) + _VAL) << 3;
    _X += ((csLft1_xoff + 1) * -sign_(_VAL));
    set_xy(id, _X, y);
    GO_update_cs();
    hspd = byte_negate(hspd);
    hspd_dir = byte_dir(hspd);
}
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
SpikeTrap_out_of_bounds(id);
