if (is_ancestor(object_index, 57))
{
    SwordHB_xoff = SwordHB_XOFF * facing_dir;
    SwordHB_yoff = SwordHB_YOFF;
}
else if (is_ancestor_(object_index, 60, 71, 30))
{
    SwordHB_xoff = SwordHB_XOFF << inRange(timer, 3, 12);
    SwordHB_xoff *= facing_dir;
    if (is_ancestor_(object_index, 71, 30))
    {
        if (timer >= 13 || (timer >= 3 && !facing_dir))
        {
            SwordHB_xoff++;
        }
    }
    if (behavior == BVR_ATKL)
    {
        SwordHB_yoff = 25;
    }
    else
    {
        SwordHB_yoff = 9;
    }
}
else if (is_ancestor(object_index, 64))
{
    SwordHB_xoff = SwordHB_XOFF * facing_dir;
    if (ver == 2 || inRange(timer, 3, 8))
    {
        SwordHB_xoff *= 2;
    }
    SwordHB_yoff = SwordHB_YOFF;
    if (behavior == 5)
    {
        SwordHB_yoff += 8;
    }
}
else if (is_ancestor_(object_index, 80, 69))
{
    if (behavior & 1 || (behavior == 2 && timer < 8))
    {
        SwordHB_xoff = SwordHB_XOFF1 * -facing_dir;
    }
    else
    {
        SwordHB_xoff = SwordHB_XOFF2 * facing_dir;
    }
    if (inRange(timer, 3, 12))
    {
        SwordHB_xoff *= 2;
    }
    SwordHB_yoff = SwordHB_YOFF;
    if (behavior < 3)
    {
        SwordHB_yoff += 8;
    }
}
else if (is_ancestor(object_index, 88))
{
    SwordHB_xoff = SwordHB_XOFF * facing_dir;
    SwordHB_yoff = SwordHB_YOFF;
}
else if (is_ancestor(object_index, 26))
{
    if (attack_state)
    {
        switch (attack_state)
        {
            default:
                SwordHB_xoff = -SwordHB_XOFF * facing_dir;
                break;
            case attack_state_DRAWBACK:
                SwordHB_xoff = -SwordHB_XOFF * facing_dir;
                break;
            case attack_state_SWING:
                SwordHB_xoff = SwordHB_XOFF * facing_dir;
                break;
        }
        SwordHB_yoff = SwordHB_YOFF + 9;
    }
}
else if (is_ancestor(object_index, 29))
{
}
