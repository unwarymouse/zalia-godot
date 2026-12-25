can_draw_self = 1;
if (cs & 4 && g.counter1 & 16)
{
    sprite = 183;
}
else
{
    sprite = 182;
}
arm = 0;
if (timer)
{
    arm = 184;
    Arm_xoff = 4 * -facing_dir;
}
