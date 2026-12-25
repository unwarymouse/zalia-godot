if (g.can_use_FrameIndicator)
{
    var _x = view_xview[0];
    if (useC1 && !(g.counter0 & 1))
    {
        draw_circle_colour(_x + XOFF_C1, YOFF, C_RAD3, COL1, COL1, 0);
    }
    if (useC2 && !(g.counter0 & 3))
    {
        draw_circle_colour(_x + XOFF_C2, YOFF, C_RAD3, COL2, COL2, 0);
    }
    if (useC3 && !(g.counter0 & 7))
    {
        draw_circle_colour(_x + XOFF_C3, YOFF, C_RAD3, COL3, COL3, 0);
    }
}
