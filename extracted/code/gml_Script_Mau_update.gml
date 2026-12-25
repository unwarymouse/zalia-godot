GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
counter = (counter + 1) & 255;
if (!(counter & 63) && is_facing_pc(id) && avail_uidx_goc(32) != -1)
{
    GOC1_create(xl, yt, facing_dir, projectile, projectile_ver, id, global.PI_MOB_BLU);
}
if (counter & 32)
{
    if (counter & 64)
    {
        vspd = -VSPD1 & 255;
    }
    else
    {
        vspd = VSPD1 & 255;
    }
    updateY();
}
else
{
    updateX();
}
if (ver == 2 && facing_dir == global.pc.facing_dir)
{
    var _DIST = abs(global.pc.x - x);
    if (_DIST >= MIN_DIST)
    {
        facing_dir = -global.pc.facing_dir;
        hspd = (abs8b(hspd) * facing_dir) & 255;
        var _X = global.pc.x + (_DIST * global.pc.facing_dir);
        set_xy(id, _X, y);
    }
}
