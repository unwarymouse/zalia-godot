with (global.pc)
{
    var _DIST1 = 8;
    SwordHB_w_ = SwordHB_w >> 1;
    SwordHB_h_ = SwordHB_h >> 1;
    if (attack_bits & 3)
    {
        SwordHB_xoff = ((_DIST1 + SwordHB_w_) * x_scale_prev) - SwordHB_w_;
    }
    else if (attack_bits & 4)
    {
        SwordHB_xoff = -1 - SwordHB_w_;
    }
    else if (x_scale_prev)
    {
        SwordHB_xoff = 3 - SwordHB_w_;
    }
    else
    {
        SwordHB_xoff = -9 - SwordHB_w_;
    }
    if (!g.mod_fix_og_swordhb_exploit && qual_SwordHB_xoff_bug() && !(f.items & 32768))
    {
        SwordHB_xoff += 2;
    }
    if (behavior == behavior_STAB_DOWN || behavior == behavior_STAB_UP)
    {
        SwordHB_yoff = 0;
    }
    else
    {
        SwordHB_yoff = 7;
    }
    SwordHB_xoff += g.HB_ADJ_X;
    SwordHB_yoff += g.HB_ADJ_Y;
    SwordHB_x = viewXL() + view_xl_dist + SwordHB_xoff;
    SwordHB_y = SwordHB_y_base + SwordHB_yoff;
    var _SwordHB_xc = SwordHB_x + SwordHB_w_;
    var _SwordHB_yc = SwordHB_y + SwordHB_h_;
    SwordHB_can_draw = SwordHB_collidable;
    SwordHB2_collidable = SwordHB_collidable && attack_bits & 3;
    SwordHB2_can_draw = SwordHB2_collidable;
    if (is_cucco)
    {
        SwordHB2_w = Cucco_SwordHB_W;
        SwordHB2_h = Cucco_SwordHB_H;
    }
    else
    {
        SwordHB2_w = SwordHB2_W;
        SwordHB2_h = SwordHB2_H;
    }
    var _SwordHB2_w_ = SwordHB2_w >> 1;
    var _SwordHB2_h_ = SwordHB2_h >> 1;
    var _YOFF = 3;
    if (attack_bits & 3)
    {
        SwordHB2_h += _YOFF;
    }
    var _XOFF = ((_DIST1 + _SwordHB2_w_) * x_scale_prev) - _SwordHB2_w_;
    SwordHB2_xl = viewXL() + view_xl_dist + _XOFF;
    SwordHB2_yt = y_prev + SwordHB2_YOFF;
    SwordHB2_yt += (10 * sign(attack_bits & 2));
    if (attack_bits & 2)
    {
        SwordHB2_yt -= _YOFF;
    }
}
