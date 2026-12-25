if (timer)
{
    BodyHB_idx = BODY_HB_IDX_TALL;
    cs_off_idx = CS_OFF_IDX_TALL;
}
else
{
    BodyHB_idx = BODY_HB_IDX_SHRT;
    cs_off_idx = CS_OFF_IDX_SHRT;
}
if (!(g.counter1 & 63) && rand() & 1)
{
    shoot_timer = 10;
}
GO_update_cs();
Enemy_update_3();
var _OCS;
if (COLLISION_VER == 2)
{
    _OCS = ocs;
    var _BITS = 3 << (3 * !facing_dir);
    var _DIST = (ww_ - 4) * facing_dir;
    if (timer)
    {
        _DIST = 4 * facing_dir;
    }
    if (wINwAll((x + _DIST) - 4, 8, viewXL(), viewW()))
    {
        ocs &= ~_BITS;
    }
    else
    {
        ocs |= _BITS;
    }
}
GOB_update_2();
if (COLLISION_VER == 2)
{
    ocs = _OCS;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
GOB_update_1(cs & 4);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (!(g.counter1 & 63))
{
    facing_dir = dir_to_pc(id);
}
hspd = 0;
if (!timer)
{
    if (!g.counter1)
    {
        timer = 80;
    }
    counter = (counter + 1) & 255;
    Enemy_update_2();
}
if (shoot_timer)
{
    shoot_timer--;
    if (!shoot_timer && avail_uidx_goc(32) != -1)
    {
        var _xl = xl;
        var _yt = yt;
        if (g.mod_ZoraProjectileXY)
        {
            var _YOFF = 4;
            if (timer)
            {
                if (facing_dir)
                {
                    _xl = x;
                }
                else
                {
                    _xl = x - 8;
                }
                _yt = yt + _YOFF;
            }
            else
            {
                if (facing_dir)
                {
                    _xl = x + 8;
                }
                else
                {
                    _xl = xl;
                }
                _yt = y;
            }
        }
        else
        {
            if (timer)
            {
                if (facing_dir)
                {
                    _xl += 14;
                }
                else
                {
                    _xl += -8;
                }
            }
            if (timer)
            {
                _yt += 4;
            }
            else
            {
                _yt += 12;
            }
        }
        GOC1_create(_xl, _yt, facing_dir, projectile, projectile_ver, id, global.PI_MOB_RED);
    }
}
