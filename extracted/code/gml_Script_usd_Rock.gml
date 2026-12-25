can_draw_self = 1;
if (is_ancestor(object_index, 243) && state == state_NORMAL && g.counter1 & 16)
{
    if (g.counter1 & 32)
    {
        draw_yoff = -2;
    }
    else
    {
        draw_yoff = 2;
    }
}
else
{
    draw_yoff = 0;
}
xScale = facing_dir;
if (g.counter1 & 4 && state == state_NORMAL)
{
    yScale = -1;
}
else
{
    yScale = 1;
}
