arm = 0;
rock = 0;
can_draw_self = 1;
if (behavior)
{
    arm = 171;
    armXScale = xScale;
    if (behavior == 2)
    {
        armXScale = -xScale;
    }
    armYScale = 1;
    if (behavior == 2)
    {
        armYScale = -1;
    }
    Arm_xoff = 0;
    if (control < 7)
    {
        Arm_xoff = -8;
    }
    if (behavior == 2)
    {
        Arm_xoff = 8;
    }
    Arm_xoff *= xScale;
    Arm_yoff = 0;
    if (behavior == 2)
    {
        Arm_yoff = 3;
    }
    Arm_yoff += -8;
    if (behavior == 1)
    {
        rock = 357;
        rockXOff = Arm_xoff + (11 * -armXScale);
        rockYOff = Arm_yoff - 4 - 0;
    }
}
