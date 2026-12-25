if (!(counter & 127))
{
    timer = 16;
}
if (timer == 1 && avail_uidx_goc(32) != -1)
{
    with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver, id))
    {
        counter = 64;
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
if (!g.counter1)
{
    vspd = 208;
}
updateY();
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
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
    counter = (counter + 1) & 255;
}
GO_vspd_update1();
facing_dir = dir_to_pc(id);
