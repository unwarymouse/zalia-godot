can_draw_self = 1;
switch (sub_state)
{
    case ST_SUB1_IDLE:
        GOB_udp_1(16);
        yScale = 1;
        break;
    case ST_SUB1_JUMP:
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
    case ST_SUB1_RESF:
        GOB_udp_1(8);
        yScale = -1;
        break;
}
