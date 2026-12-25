if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hb)
{
    exit;
}
if (!BodyHB_can_draw)
{
    exit;
}
if (BodyHB_r)
{
    draw_circ_(BodyHB_color, BodyHB_xl, BodyHB_yt, BodyHB_r, 1, 1);
}
else
{
    draw_rect_(BodyHB_color, BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, 1, 1);
}
