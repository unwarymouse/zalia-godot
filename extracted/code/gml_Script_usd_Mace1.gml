can_draw_self = 1;
if (isVal(g.counter1 & 12, 4, 8))
{
    xScale = -1;
}
else
{
    xScale = 1;
}
if (g.counter1 & 8)
{
    yScale = -1;
}
else
{
    yScale = 1;
}
xScale *= facing_dir;
xScale *= -1;
