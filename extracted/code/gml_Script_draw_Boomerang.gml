if (can_draw_self)
{
    GameObject_draw_1a(sprite, palidx);
}
if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hb)
{
    exit;
}
if (!can_draw_catch_hb || !state)
{
    exit;
}
can_draw_catch_hb = 0;
draw_rect_(65280, catchX, catchY, CATCH_W, CATCH_H, 0.5);
