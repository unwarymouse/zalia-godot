can_draw_self = 1;
switch (ver)
{
    case 1:
        GOB_udp_1(8);
        break;
    case 2:
        GOB_udp_1(8);
        if (vspd & 128)
        {
            yScale = 1;
        }
        else
        {
            yScale = -1;
        }
        break;
    case 3:
        break;
}
