if (g.counter1 & 4)
{
    xScale = -1;
}
else
{
    xScale = 1;
}
can_draw_self = state && rectInView(xl, yt - 16, 8, 32);
update_draw_xy();
