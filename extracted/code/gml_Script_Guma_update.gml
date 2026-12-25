if (!g.counter1)
{
    vspd = 208;
}
if (counter < 216 && !(counter & 31))
{
    behavior = (behavior + 1) & 255;
    timer = 15;
}
if (timer == 1 && avail_uidx_goc(32) != -1)
{
    behavior = 1;
    with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver))
    {
        hspd = (hspd >> 1) | (hspd & 128);
        vspd = 213;
    }
}
if (counter & 64)
{
    hspd = 248;
}
else
{
    hspd = 8;
}
updateY();
counter = (counter + 1) & 255;
GO_update_cs();
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
GO_vspd_update1();
GOB_update_1(1);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
if (!(g.counter1 & 15))
{
    facing_dir = dir_to_pc(id);
}
