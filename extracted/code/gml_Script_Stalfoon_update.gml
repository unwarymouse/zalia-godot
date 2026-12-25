hspd_impel = 0;
if (cs & 16)
{
    enemy_collide_pc_body();
}
GO_update_cs();
GOB_update_2();
facing_dir = dir_to_pc(id);
if (hspd_pushback)
{
    hspd_impel = byte_dir(hspd_pushback);
}
GOB_update_1(1);
GO_update_cs();
updateX();
switch (hover_type)
{
    case 1:
        var _TIMING = 7;
        if (hp <= (SPAWN_HP >> 1))
        {
            _TIMING = 3;
        }
        if (!(g.counter1 & _TIMING))
        {
            var _Y_OFF = 1;
            if (g.counter1 & 32)
            {
                set_xlyt(id, xl, yt - _Y_OFF);
            }
            else
            {
                set_xlyt(id, xl, yt + _Y_OFF);
            }
        }
        break;
    case 2:
        vspd = byte(vspd + vspd_add_dir);
        if (abs8b(vspd) == VSPD_MAX)
        {
            vspd_add_dir *= -1;
        }
        updateY();
        break;
}
var _home_dir = sign(x - global.pc.x);
var _c1 = ocsH3(id);
var _c2 = ocsH1(id) && is_aggro;
if (_c1 | _c2 && abs(spawn_yt - global.pc.yt) <= 41)
{
    is_aggro = 1;
    var _dist = abs(x - global.pc.x);
    _c1 = _dist < 80 && global.pc.hspd_dir != facing_dir;
    _c2 = _dist >= 88 && global.pc.hspd_dir == facing_dir;
    if (is_facing_pc_(id))
    {
        _c2 &= (abs(global.pc.hspd_impel) || _dist >= DIST_ATK);
        if ((_c1 || _c2) && global.pc.hspd)
        {
            _c1 &= (abs8b(hspd) < HSPD_MAX_AWAY);
            _c2 &= (abs8b(hspd) < HSPD_MAX_TWRD);
            if ((_c1 || _c2) && abs8b(hspd) < abs8b(global.pc.hspd))
            {
                hspd = byte(hspd + global.pc.hspd_dir);
                hspd_impel = global.pc.hspd_dir;
            }
        }
        if (_dist < DIST_ATK && (!hspd || sign8b(hspd) == _home_dir) && abs8b(hspd) <= HSPD_TO_HOME && !hspd_impel)
        {
            if (hspd < byte(HSPD_TO_HOME * _home_dir))
            {
                hspd = byte(hspd + _home_dir);
                hspd_impel = _home_dir;
            }
        }
    }
    counter = byte(counter + 1);
    if (!(counter & 63))
    {
        if (_dist >= (DIST_ATK - 8) && is_facing_pc_(id) && global.pc.hspd_dir == facing_dir && avail_uidx_goc(32) != -1)
        {
            GOC1_create(xl, yt, facing_dir, projectile, projectile_ver, id, global.PI_MOB_BLU);
            if (counter < 128)
            {
                counter = 160;
            }
            else
            {
                counter = 0;
            }
        }
        else
        {
            counter &= 127;
        }
    }
}
else
{
    if (is_aggro)
    {
        counter |= 1;
        timer = DUR_PACE;
    }
    is_aggro = 0;
    counter &= 127;
    if (!(counter & 1))
    {
        hspd = byte(HSPD_PACE * facing_dir);
        hspd_impel = facing_dir;
    }
    if (!timer)
    {
        if (counter & 1)
        {
            facing_dir *= -1;
        }
        timer = DUR_PACE;
        counter = byte(counter + 1);
    }
}
if (!hspd_impel)
{
    hspd = byte(hspd + -sign8b(hspd));
    if (sign8b(hspd) != _home_dir && abs8b(hspd) > abs8b(global.pc.hspd))
    {
        hspd = byte(hspd + -sign8b(hspd));
    }
}
