can_draw_self = 1;
if (timer < FADE_CUE1)
{
    var _val = 1;
    if (timer < FADE_CUE2)
    {
        _val = 2;
    }
    if (timer < FADE_CUE3)
    {
        _val = 4;
    }
    can_draw_self = !(g.counter1 & _val);
}
if (g.counter1 & 4)
{
    xScale = -1;
}
else
{
    xScale = 1;
}
HostileFire_udp_1();
