if (stun_timer)
{
    GOB_update_2();
    exit;
}
GOB_update_2a();
if (ver == 1 || !NEED_CROSS || f.items & 32)
{
    update_EF11();
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
switch (ver)
{
    default:
        var _HSPD = hspd;
        facing_dir = dir_to_pc(id);
        hspd += (global.pc.hspd + DC91_carry(id));
        hspd = hspd + ((8 * facing_dir) & 255) + (hspd > 255);
        hspd &= 255;
        updateX();
        hspd = _HSPD;
        facing_dir = hspd_dir;
        if (!counter)
        {
            if (!timer)
            {
                counter = 1;
                hspd_impel_dir = facing_dir;
                var _DIST = yt - g.view_yt_og;
                if (_DIST < 72 || _DIST >= 200)
                {
                    if (_DIST >= 200)
                    {
                        vspd = byte(-8);
                    }
                    else
                    {
                        vspd = byte(8);
                    }
                }
                else if (rand() & 1)
                {
                    vspd = byte(-8);
                }
                else
                {
                    vspd = byte(8);
                }
            }
        }
        else
        {
            updateY();
            hspd = (hspd + -hspd_impel_dir) & 255;
            if (hspd == ((32 * -hspd_impel_dir) & 255))
            {
                counter = 0;
                timer = 32;
            }
            hspd_dir = byte_dir(hspd);
        }
        break;
    case 3:
        if (!counter)
        {
            if (sign_(x > g.rm_w_) == byte_dir(hspd) && abs(x - g.rm_w_) >= ((g.rm_w_ >> 3) * 5))
            {
                counter = 1;
                hspd_impel_dir = -byte_dir(hspd);
            }
        }
        else
        {
            updateY();
            if (g.counter0 & 1)
            {
                hspd = (hspd + hspd_impel_dir) & 255;
            }
            if (hspd == ((HSPD1 * hspd_impel_dir) & 255))
            {
                counter = 0;
                if (depth == DEPTH1)
                {
                    GO_depth_init(DEPTH2);
                }
                else
                {
                    GO_depth_init(DEPTH1);
                }
            }
            hspd_dir = byte_dir(hspd);
        }
        updateX();
        facing_dir = hspd_dir;
        break;
}
