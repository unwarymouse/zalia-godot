TEST_A1 = 0;
if (TEST_A1)
{
    body_type = 1 + (irandom(255) & 1);
    eyes_type = 1 + (irandom(255) & 1);
}
switch (body_type)
{
    case 1:
        BODY1_SPR_NORM = 108;
        BODY1_SPR_SQSH = 109;
        BODY1_SPR_BALL = 110;
        break;
    case 2:
        BODY1_SPR_NORM = 124;
        BODY1_SPR_SQSH = 125;
        BODY1_SPR_BALL = 126;
        break;
}
if (abilities & 4)
{
    RPB = irandom(15) << 4;
}
