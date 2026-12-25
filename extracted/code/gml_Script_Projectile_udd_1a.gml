can_draw_self = 1;
if (g.counter1 & 8)
{
    xScale = 1;
    yScale = 1;
}
else
{
    xScale = -1;
    yScale = -1;
}
if (g.counter1 & 4)
{
    yScale = -1;
}
xScale *= facing_dir;
