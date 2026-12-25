var _DUR = 48;
if (counter == (DUR_COOLDOWN + _DUR))
{
    counter = _DUR;
}
else
{
    counter = (counter + 1) & 255;
}
if (counter == DUR_COOLDOWN)
{
    for (var _i = 0; _i < 2; _i++)
    {
        if (avail_uidx_goc(32) == -1)
        {
            continue;
        }
        with (GOC1_create(x - 4, yt - 4, sign_(_i), projectile, projectile_ver))
        {
            vspd = 224;
            hspd = (16 * facing_dir) & 255;
        }
    }
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
GO_update_cs();
GOB_update_2();
GO_update_cs();
if (!(g.counter1 & 7))
{
    var _Y_OFF = 1;
    if (g.counter1 & 32)
    {
        set_xy(id, x, y - _Y_OFF);
    }
    else
    {
        set_xy(id, x, y + _Y_OFF);
    }
}
