if (counter & 3)
{
    if (g.counter1 & 16)
    {
        vspd = 4;
    }
    else
    {
        vspd = 252;
    }
    updateY();
    updateX();
    GOB_update_cs_2a();
    GOB_update_2();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
}
switch (counter & 3)
{
    case 0:
        if (timer)
        {
            break;
        }
        hspd = (32 * -sign_(global.pc.hspd_dir)) & 255;
        set_hspd_dir();
        hspd_dir_reset = hspd_dir;
        facing_dir = hspd_dir;
        var _X = viewXR() - ww_;
        if (hspd_dir)
        {
            _X = viewXL() + ww_;
        }
        var _Y = RESET_Y;
        if (cam_yt_range())
        {
            _Y = global.pc.yt - 43;
        }
        set_xy(id, _X, _Y);
        if (global.pc.hspd)
        {
            timer = 16;
        }
        else
        {
            timer = 80;
        }
        var _extra = 0;
        _extra = abs(0.4666666666666667);
        _extra = round(timer * _extra);
        if (hspd_dir)
        {
            set_xy(id, viewXL() - ww_, y);
        }
        else
        {
            set_xy(id, viewXR() + ww_, y);
        }
        _extra += (abs(x - _X) div (abs8b(hspd) >> 4));
        timer += _extra;
        counter = (counter + 1) & 255;
        break;
    case 1:
        if (timer)
        {
            break;
        }
        timer = 64;
        counter = (counter + 1) & 255;
        break;
    case 2:
        if (timer)
        {
            set_xy(id, x, y - 1);
            hspd = (hspd + -hspd_dir_reset) & 255;
            hspd_dir = byte_dir(hspd);
        }
        else
        {
            counter = (counter + 1) & 255;
        }
        break;
    case 3:
        if (!(g.counter1 & 47) && !(cs & 4) && avail_uidx_goc(32) != -1)
        {
            with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver))
            {
                hspd = 0;
            }
        }
        if (!wINw(xl, ww, viewXL(), viewXR()))
        {
            timer = 191;
            counter = (counter + 1) & 255;
        }
        break;
}
