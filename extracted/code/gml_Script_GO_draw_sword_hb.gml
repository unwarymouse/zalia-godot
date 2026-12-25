if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hb)
{
    exit;
}
if (!variable_instance_exists(id, "SwordHB_can_draw"))
{
    exit;
}
if (SwordHB_can_draw && SwordHB_w)
{
    draw_rect_(SwordHB_color, SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h, 1, 1);
}
if (id == global.pc && SwordHB2_can_draw)
{
    draw_rect_(16777215, SwordHB2_xl, SwordHB2_yt, SwordHB2_w, SwordHB2_h, 1, 1);
}
