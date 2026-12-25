if (ver == 1)
{
    attack_dist = ATCK_DIST1;
}
else
{
    attack_dist = ATCK_DIST2;
}
if (behavior == BVR_ATKL || behavior == BVR_ATKH)
{
    update_EF11();
    if (!GOB_sword_collision_2a())
    {
        GOB_sword_collision_1a();
    }
}
if (behavior && !timer)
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
    if (behavior == BVR_ATKH && (ver == 1 || ver == 3) && avail_uidx_goc(32) != -1)
    {
        if (inRange(x, g.view_xl_og, g.view_xr_og) || abs(x - global.pc.x) < attack_dist)
        {
            var _XL = xl + (ver == 3);
            var _YT = yt + 5;
            with (GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver, id, palidx_def))
            {
                hspd = (40 * facing_dir) & 255;
                vspd = 232;
            }
        }
    }
    if (behavior)
    {
        timer = DUR_ATK_STAB;
    }
}
GO_update_cs();
GOB_update_2();
Enemy_update_1();
