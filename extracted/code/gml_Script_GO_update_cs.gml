updateCSPoints();
GO_update_cs_1();
var _IS_PC = id == global.pc;
if (_IS_PC && !(cs & 3) && !pc_is_cucco())
{
    if (hspd_dir)
    {
        var _VAL = inst_collide_solid_type(id, csRgt1X, csRgt1Y + 8) | inst_collide_solid_type(id, csRgt2X, csRgt1Y + 16);
        if (_VAL & 1)
        {
            cs |= 1;
        }
    }
    else
    {
        var _VAL = inst_collide_solid_type(id, csLft1X, csLft1Y + 8) | inst_collide_solid_type(id, csLft2X, csLft1Y + 16);
        if (_VAL & 1)
        {
            cs |= 2;
        }
    }
}
if (_IS_PC)
{
    if (g.view_lock_boss && !g.EnterRoom_control_timer)
    {
        var _cs = 0;
        if (csRgt1X >= viewXR())
        {
            _cs |= 1;
        }
        if (csLft1X < viewXL())
        {
            _cs |= 2;
        }
        if (csBtm1Y >= viewYB())
        {
            _cs |= 4;
        }
        if (csTop1Y < viewYT())
        {
            _cs |= 8;
        }
        _cs &= g.view_lock_boss;
        if (_cs)
        {
            if ((_cs & 3) == dir8b(hspd_dir))
            {
                cs |= (_cs & 3);
            }
            if (_cs & 8 && vspd & 128)
            {
                cs |= 8;
            }
        }
    }
    if ((yt < 0 || yb > g.rm_h) && !is_undefined(colliding_elevator) && instance_exists(colliding_elevator))
    {
        var _Y1 = g.rm_h - 1;
        if (hspd_dir)
        {
            csRgt1Y = clamp(csRgt1Y, 0, _Y1);
            csRgt2Y = clamp(csRgt2Y, 0, _Y1);
            if (csRgtColliding() & 1)
            {
                cs |= 1;
            }
        }
        else
        {
            csLft1Y = clamp(csLft1Y, 0, _Y1);
            csLft2Y = clamp(csLft2Y, 0, _Y1);
            if (csLftColliding() & 1)
            {
                cs |= 2;
            }
        }
        updateCSPoints();
    }
    if (instance_exists(Ganon1) && !Ganon1.pc_is_inside)
    {
        var _G_XL = Ganon1.xl;
        var _G_YT = Ganon1.yt;
        var _G_W = Ganon1.ww;
        var _G_H = Ganon1.hh;
        if (hspd_dir)
        {
            if (point_in_rect(csRgt1X, csRgt1Y, _G_XL, _G_YT, _G_W, _G_H) || point_in_rect(csRgt2X, csRgt2Y, _G_XL, _G_YT, _G_W, _G_H))
            {
                cs |= 1;
            }
        }
        else if (point_in_rect(csLft1X, csLft1Y, _G_XL, _G_YT, _G_W, _G_H) || point_in_rect(csLft2X, csLft2Y, _G_XL, _G_YT, _G_W, _G_H))
        {
            cs |= 2;
        }
        if (point_in_rect(csTop1X, csTop1Y, _G_XL, _G_YT, _G_W, _G_H) || point_in_rect(csTop2X, csTop2Y, _G_XL, _G_YT, _G_W, _G_H))
        {
            cs |= 8;
        }
        if (csBtm1Y <= (_G_YT + 2))
        {
            if (point_in_rect(csBtm1X, csBtm1Y, _G_XL, _G_YT, _G_W, _G_H) || point_in_rect(csBtm2X, csBtm2Y, _G_XL, _G_YT, _G_W, _G_H))
            {
                cs |= 4;
            }
        }
    }
}
