if (scr_draw)
{
    script_execute(scr_draw);
}
else if (can_draw_self)
{
    GameObject_draw_1a(sprite, palidx);
}
if (argument0)
{
    GO_debug_draw_1a();
}
