attack_dist = ATK_DIST;
if (behavior && !timer)
{
    if (avail_uidx_goc(32) != -1)
    {
        if (inRange(x, g.view_xl_og, g.view_xr_og) || abs(x - global.pc.x) < attack_dist)
        {
            var _YT = yt + (17 * (behavior == BVR_ATK1));
            var _P = GOC1_create(xl, _YT, facing_dir, projectile, projectile_ver, id);
            if (behavior == BVR_ATK2)
            {
                _P.vspd = 240;
            }
            else
            {
                _P.vspd = rand() & 16;
            }
            _P.facing_dir_spawn = facing_dir;
            _P.isHighAttack = behavior == BVR_ATK2;
        }
    }
    behavior = BVR_IDLE;
}
GO_update_cs();
GOB_update_2();
Enemy_update_1();
