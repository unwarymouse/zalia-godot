if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hb)
{
    exit;
}
if (!trig_canDraw)
{
    exit;
}
trig_canDraw = 0;
if (move_dirs & 3)
{
    draw_rect_(trig_color, trig_hori_x, trig_hori_y, trig_hori_w, trig_hori_h, 1, 1);
}
if (move_dirs & 12)
{
    draw_rect_(trig_color, trig_vert_x, trig_vert_y, trig_vert_w, trig_vert_h, 1, 1);
}
