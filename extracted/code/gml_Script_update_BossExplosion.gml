if (timer)
{
    GO_udp_1();
    if (!is_undefined(scr_udp))
    {
        script_execute(scr_udp);
    }
    update_draw_xy();
}
else
{
    state = 0;
}
