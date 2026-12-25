GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 240;
    counter = !counter;
}
GO_vspd_update1();
updateY();
if (cs & 3)
{
    facing_dir = -facing_dir;
    hspd = byte_negate(hspd);
}
updateX();
if (ver == 2 && state == state_EXPLODE)
{
    with (GOC1_create(x - 4, yt, facing_dir, projectile, projectile_ver))
    {
        hspd = 0;
    }
}
