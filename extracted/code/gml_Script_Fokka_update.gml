var _RAND = rand();
update_EF11();
if (behavior)
{
    if (behavior == BVR_ATKH || behavior == BVR_ATKL)
    {
        if (abilities & 32 && avail_uidx_goc(32) != -1)
        {
            var _XL = xl;
            var _YT = yt + (10 * (behavior == BVR_ATKL));
            GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver);
            behavior = 0;
        }
        if (!GOB_sword_collision_2a())
        {
            GOB_sword_collision_1a();
        }
    }
    if (!timer)
    {
        if (behavior == BVR_DRWH)
        {
            behavior = BVR_ATKH;
        }
        else if (behavior == BVR_DRWL)
        {
            behavior = BVR_ATKL;
        }
        else
        {
            behavior = 0;
        }
        if (behavior)
        {
            timer = DUR_ATK_STAB;
        }
    }
}
if (GOB_shield_collision_1a())
{
    exit;
}
GO_update_cs();
GO_update_cam_vars();
if (yt >= (cam_yb_max() + 24))
{
    GOB_despawn(id);
    exit;
}
GOB_update_2a();
if (pc_sword_collided_solid_body)
{
    exit;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
updateY();
if (cs & 8)
{
    vspd = 16;
}
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
GOB_update_1(cs & 4);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (global.pc.ogr)
{
    if ((global.pc.yt + 5) >= yt)
    {
        ShieldHB_idx = ShieldHB_IDX_LOW;
    }
    else
    {
        ShieldHB_idx = ShieldHB_IDX_HGH;
    }
}
else if (Input.Attack_pressed)
{
    if (Input.dHeld)
    {
        ShieldHB_idx = ShieldHB_IDX_LOW;
    }
    else
    {
        ShieldHB_idx = ShieldHB_IDX_HGH;
    }
}
facing_dir = dir_to_pc(id);
if (cs & 4 && !(_RAND & 31))
{
    set_xy(id, x, y - 1);
    hspd = (HSPD_JUMP * facing_dir) & 255;
    vspd = JUMP_VEL;
}
else
{
    if (cs & 4)
    {
        if (global.pc.hspd)
        {
            hspd = global.pc.hspd;
        }
        else if (g.counter1 & 64)
        {
            hspd = HSPD_PACE & 255;
        }
        else
        {
            hspd = -HSPD_PACE & 255;
        }
        hspd = (hspd >> 1) | (hspd & 128);
    }
    if (!(cs & 4) || !behavior)
    {
        counter = (counter + 1) & 255;
        var _VAL = 63;
        if (ver == 2)
        {
            _VAL = 31;
        }
        if (!(counter & _VAL))
        {
            if (_RAND & 2)
            {
                behavior = BVR_DRWL;
            }
            else
            {
                behavior = BVR_DRWH;
            }
            timer = DUR_ATK_DRAW;
        }
    }
}
