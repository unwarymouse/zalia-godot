if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (ver == 2 && acheManTimer)
{
    acheManTimer--;
    if (acheManTimer == (ACHEMAN_DUR >> 1) && avail_uidx_goc(32) != -1)
    {
        GOC1_create(xl, yt + 2, facing_dir, projectile, projectile_ver);
    }
    facing_dir = dir_to_pc(id);
}
else
{
    if (!behavior)
    {
        facing_dir = dir_to_pc(id);
        var _page_COUNT = cam_x_range() >> 8;
        var _page_IDX = (xl >> 8) - (cam_xl_min() >> 8);
        var _IN_DIST = byte(goDist1() + attack_dist) < byte(attack_dist << 1);
        var _C1 = _page_COUNT > 2;
        var _C2 = !_C1 || !isVal(_page_IDX, 0, _page_COUNT - 1);
        var _C3 = 0;
        if (abs(x - cam_xl_min()) < 128)
        {
            _C3 = 1;
        }
        if (abs(x - cam_xr_max()) < 128)
        {
            _C3 = 2;
        }
        var _C4 = dir8b(global.pc.x - x);
        var _A1 = !_C2 && _C1;
        var _A2 = _C2 && _IN_DIST && (_C1 || !_C3);
        var _A3 = _C2 && _IN_DIST && !_C1 && _C3 == _C4;
        _A1 *= (1 + (_page_IDX != 0));
        _A2 *= (1 + !(rand() & 1));
        _A3 *= _C3;
        var _ATK_DIR = _A1 | _A2 | _A3;
        if (_ATK_DIR)
        {
            if (is_hostile || !(g.counter0 & 127))
            {
                hspd = (8 * bit_dir(_ATK_DIR)) & 255;
                if (is_hostile)
                {
                    vspd = 64;
                }
                else
                {
                    vspd = 32;
                }
                behavior = 1;
            }
        }
    }
    if (behavior)
    {
        updateX();
        vspd = (vspd - 1) & 255;
        if (!vspd)
        {
            acheManTimer = ACHEMAN_DUR;
        }
        updateY();
        if (yt < IDLE_Y)
        {
            set_xlyt(id, xl, IDLE_Y);
            vspd = 0;
            behavior = 0;
        }
    }
}
GOB_update_2();
if (cs & 16 && is_hostile)
{
    enemy_collide_pc_body();
}
