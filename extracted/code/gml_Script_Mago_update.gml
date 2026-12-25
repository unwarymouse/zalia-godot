facing_dir = dir_to_pc(id);
counter = (counter - 1) & 255;
if (inRange(counter, 224, 255))
{
    if (counter & 1)
    {
        update_EF11();
    }
}
else if (inRange(counter, 192, 223))
{
    if (counter == (ATK_CUE - 2) && avail_uidx_goc(32) != -1)
    {
        with (GOC1_create(x, y, facing_dir, projectile, projectile_ver))
        {
            spawn_xl = other.xl + (8 * facing_dir);
            if (g.mod_MAGO_ADJ1)
            {
                spawn_xl = other.x + (4 * facing_dir);
                spawn_xl -= ww_;
            }
            spawn_yt = other.yb - hh;
            set_xy(id, spawn_xl + ww_, spawn_yt + hh_);
            hspd = (12 * facing_dir) & 255;
        }
    }
    GOB_update_2();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
}
else if (inRange(counter, 160, 191))
{
    if (!(counter & 1))
    {
        update_EF11();
    }
}
else if (inRange(counter, 0, 159))
{
    stun_timer = 0;
    if (counter == 0)
    {
        var _RAND = rand();
        var _x = g.view_xl_og + _RAND + ww_;
        var _y = y;
        if (g.mod_MAGO_ADJ3 && _RAND & 1 && instance_number(object_index) == 1)
        {
            var _DIST = 48;
            _x = clamp(_x, global.pc.x - _DIST, global.pc.x + _DIST);
            _x = clamp(_x, ww_, g.rm_w - ww_);
        }
        if (g.mod_MAGO_ADJ2)
        {
            _RAND = irandom(255);
            _x = g.view_xl_og + 128;
            _x += ((_RAND >> 1) * sign_(_RAND & 1));
            _x = clamp(_x, g.view_xl_og + ww_, (g.view_xr_og + 1) - ww_);
            var _NULL = -1;
            var _CLM = _x >> 3;
            var _ROW = y >> 3;
            var _clm = _CLM;
            var _row = get_ground_y(_clm << 3, _ROW << 3, 1, yb);
            if (_row == _NULL)
            {
                _x = spawn_xl + ww_;
                _y = spawn_yt + hh_;
            }
            else
            {
                if (_row == _ROW)
                {
                    _y = get_ground_y(_clm << 3, _ROW << 3, -1, yb);
                }
                else
                {
                    _y = _row << 3;
                }
                _y -= hh_;
            }
        }
        set_xy(id, _x, _y);
    }
}
