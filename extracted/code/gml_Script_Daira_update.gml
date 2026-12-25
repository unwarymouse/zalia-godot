if (ver == 2)
{
    attack_dist = 55;
}
else
{
    attack_dist = 30;
}
if (behavior && !timer)
{
    behavior++;
    if (behavior == 2)
    {
        update_EF11();
        var _C1 = !(g.spells_active & 32) && !(f.items & 4096);
        if (_C1 || !GOB_sword_collision_2a())
        {
            GOB_sword_collision_1a();
        }
        if (ver == 2 && ocsH3(id) && avail_uidx_goc(32) != -1)
        {
            if (inRange(x, g.view_xl_og, g.view_xr_og) || abs(x - global.pc.x) < attack_dist)
            {
                GOC1_create(xl, yt, facing_dir, projectile, projectile_ver);
            }
        }
    }
    if (behavior >= (3 + (ver == 1)))
    {
        behavior = 0;
    }
    else
    {
        timer = 5;
    }
}
GO_update_cs();
GOB_update_2();
Enemy_update_1();
