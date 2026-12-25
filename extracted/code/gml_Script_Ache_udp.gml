can_draw_self = 1;
yScale = 1;
draw_yoff = 0;
if (ver == 2 && acheManTimer)
{
    GO_set_sprite(id, 78);
    draw_yoff = 10;
}
else
{
    if (behavior && g.counter1 & 8)
    {
        GO_set_sprite(id, SPR_FLAP);
    }
    else
    {
        GO_set_sprite(id, SPR_IDLE);
    }
    if (!behavior)
    {
        yScale = -1;
    }
}
