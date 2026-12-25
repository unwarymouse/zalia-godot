can_draw_self = 1;
var _idx = 0;
if (ShieldHB_idx == ShieldHB_IDX_HGH)
{
    _idx += 2;
}
if (hspd && cs & 4 && !(g.counter1 & 8))
{
    _idx += 1;
}
sprite = ds_list_find_value(dl_sprites, _idx);
arm = 0;
lance1 = 0;
lance2 = 0;
if (behavior)
{
    if (ver == 2 && behavior == 3)
    {
        armXScale = 1;
        armYScale = 1;
        Arm_xoff = 0;
        Arm_yoff = 6;
    }
    else
    {
        var _bvrXOff = 1;
        if (isVal(behavior, 1, 4))
        {
            _bvrXOff = -1;
        }
        Arm_xoff = armXOff1;
        if (isVal(behavior, 2, 5))
        {
            Arm_xoff = armXOff2;
        }
        if (isVal(behavior, 3, 6))
        {
            Arm_xoff = armXOff3;
        }
        if (ver == 2 || inRange(timer, 3, 8))
        {
            Arm_xoff = Arm_xoff << 1;
        }
        Arm_xoff *= _bvrXOff;
        Arm_yoff = -8;
        armXScale = -_bvrXOff;
        armYScale = -_bvrXOff;
    }
    Arm_xoff *= facing_dir;
    armXScale *= facing_dir;
    if (ver == 1)
    {
        if (behavior >= 4)
        {
            Arm_yoff += 8;
        }
        armXScale *= -1;
        armYScale = 1;
        lance1 = 375;
        if (!isVal(behavior, 1, 4))
        {
            lance2 = 374;
        }
    }
    else if (ver == 2 && behavior == 3)
    {
        arm = 372;
    }
    else
    {
        arm = 170;
    }
}
