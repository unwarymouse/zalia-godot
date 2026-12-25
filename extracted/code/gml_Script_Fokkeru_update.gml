var _RAND = rand();
GOB_update_1(1);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
facing_dir = dir_to_pc(id);
counter = (counter + 1) & 255;
if (!(counter & 63) && avail_uidx_goc(32) != -1)
{
    with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver))
    {
        vspd = 224;
        hspd = (16 * facing_dir) & 255;
    }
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
    var _VAL = (_RAND >> 1) & 3;
    hspd = 4 << (_VAL > 1);
    if (_VAL & 1)
    {
        hspd = -hspd & 255;
    }
    vspd = (240 << (_RAND & 1)) & 255;
}
GO_vspd_update1();
