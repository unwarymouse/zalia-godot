can_draw_self = 1;
xScale = 1;
yScale = 1;
draw_yoff = 0;
if (Launch_timer || has_landed)
{
    GO_set_sprite(id, SPR_FLAM);
    var _TIMING = 2;
    if (counter < FADE_CUE && g.counter1 & _TIMING)
    {
        can_draw_self = 0;
    }
    else if (counter < FADE_CUE)
    {
        xScale = sign_(g.counter1 & (_TIMING << 1));
    }
    else
    {
        xScale = sign_(g.counter1 & _TIMING);
    }
    draw_yoff = -DRAW_YOFF;
    if (ver == 2 && Launch_timer)
    {
        draw_yoff = -6;
    }
}
else
{
    GO_set_sprite(id, SPR_BALL);
    if (g.counter1 & 2)
    {
        xScale = 1;
    }
    else
    {
        xScale = -1;
    }
    if (g.counter1 & 4)
    {
        yScale = -1;
    }
    else
    {
        yScale = 1;
    }
}
HostileFire_udp_1();
