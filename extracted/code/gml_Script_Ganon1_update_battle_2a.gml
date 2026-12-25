update_body_hb_1a();
if (!pc_is_inside && global.pc.csRgt2Y > yt)
{
    if (rectInRect(xl, yt, ww, hh, PC_HB1_xl, PC_HB1_yt, PC_HB1_W, PC_HB1_H))
    {
        var _qual = 0;
        if (((arena_w >> 1) - abs(x - arena_x) - ww_) < PC_HB1_W && hINh(yt, hh, global.pc.csLft1Y, global.pc.csLft2Y - global.pc.csLft1Y) && (PC_HB1_xl < arena_xl || (PC_HB1_xl + PC_HB1_W) > arena_xr))
        {
            _qual = 1;
        }
        else if (vspd && vspd < 128 && y > y_prev)
        {
            _qual = 1;
        }
        if (_qual)
        {
            PC_take_damage(id);
            pc_is_inside = 1;
        }
    }
}
