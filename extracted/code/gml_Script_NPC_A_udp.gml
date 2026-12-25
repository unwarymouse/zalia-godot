can_draw_self = 1;
NPC_udp_2();
xScale = sign_(x < global.pc.x);
if (tri_can_draw == 2 || counter & 24)
{
    GO_set_sprite(id, SPR_IDLE);
}
else
{
    GO_set_sprite(id, SPR_MOVE);
}
draw_xoff = 0;
draw_yoff = 0;
if (tri_can_draw == 2)
{
    tri_xOff = 2 * xScale;
    tri_yOff = -hh;
}
else
{
    tri_xOff = -24;
    tri_yOff = 0;
    tri_yOff--;
}
tri_xOff += draw_xoff;
tri_yOff += draw_yoff;
update_draw_xy();
