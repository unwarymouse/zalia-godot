if (stun_timer)
{
    GOB_update_2();
    exit;
}
var _RAND = rand();
update_EF11();
var _yt_PREV = yt;
if (vspd & 2 || !vspd)
{
    if (counter == 16)
    {
        counter = 241;
    }
    else
    {
        counter = (counter + 1) & 255;
    }
    if (counter == 248 && !(_RAND & 1) && cs & 4)
    {
        vspd = 197;
        set_xy(id, x, y - 1);
    }
}
GO_update_cs();
var _carry = 0;
if (cs & 4 && vspd < 128)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
else
{
    _carry = updateY();
}
GO_vspd_update1();
var _facingDir_COPY = facing_dir;
if (!vspd)
{
    facing_dir = dir_to_pc(id);
    _carry = DC91_carry(id);
}
if (vspd || !(cs & 4))
{
    if (vspd)
    {
        hspd = (16 * _facingDir_COPY) & 255;
    }
    else
    {
        hspd = (16 * facing_dir) & 255;
    }
    _carry = updateX();
}
if (!(g.counter1 & 63) && !(_RAND & 1))
{
    if (avail_uidx_goc(32) != -1)
    {
        GOC1_create(xl, _yt_PREV, facing_dir, projectile, projectile_ver, id, global.PI_MOB_RED);
    }
    else
    {
        _carry = 1;
    }
}
if (((counter + 8 + _carry) & 255) >= 16)
{
    BodyHB_idx = BODY_HB_IDX_SHRT;
}
else
{
    BodyHB_idx = BODY_HB_IDX_TALL;
}
if (yt < (cam_yb_max() + 24))
{
    GOB_update_2a();
    if (!pc_sword_collided_solid_body && cs & 16)
    {
        enemy_collide_pc_body();
    }
}
else
{
    GOB_despawn(id);
}
