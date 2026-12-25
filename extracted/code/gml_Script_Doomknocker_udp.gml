can_draw_self = 1;
if (cs & 4 && g.counter1 & 16)
{
    Legs_sprite = 145;
}
else
{
    Legs_sprite = 144;
}
if (timer)
{
    Arm_sprite = 146;
}
else
{
    Arm_sprite = 0;
}
Arm_xoff = 4 * -facing_dir;
