if (stun_timer)
{
    stun_timer--;
}
GO_udp_1();
palidx_base = palidx_def;
if (!is_undefined(scr_udp))
{
    script_execute(scr_udp);
}
update_draw_xy();
GO_add_palidx_set();
if (stun_timer)
{
    palidx_base = GO_update_pal_flash(stun_timer, 2);
}
palidx = palidx_base;
