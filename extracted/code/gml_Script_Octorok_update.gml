if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (!(abilities & 2))
{
    facing_dir = dir_to_pc(id);
}
counter = (counter + 1) & 255;
if (abilities & 8 && !(counter & 127))
{
    vspd = 224;
}
updateY();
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
}
else
{
    GO_vspd_update1();
    if (!vspd || vspd < vspd_grav)
    {
        if (abilities & 32 && is_facing_pc(id) && avail_uidx_goc(32) != -1)
        {
            GOC1_create(xl, yt, facing_dir, projectile, projectile_ver);
        }
    }
}
if (abilities & 2)
{
    if (cs & 3)
    {
        facing_dir = -facing_dir;
        hspd = byte_negate(hspd);
    }
    updateX();
    if (((counter << 1) & 255) == 128)
    {
        facing_dir = dir_to_pc(id);
        hspd = (8 * facing_dir) & 255;
    }
}
if (abilities & 32 && ver == 2 && !timer)
{
    timer = rand() | 128;
    if (cs & 4 && is_facing_pc(id) && avail_uidx_goc(32) != -1)
    {
        GOC1_create(xl, yt, facing_dir, projectile, projectile_ver);
    }
}
