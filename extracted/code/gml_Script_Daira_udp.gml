can_draw_self = 1;
if (cs & 4 && hspd)
{
    var _val = 4;
    if (byte(hspd + 8) < 11)
    {
        _val = 8;
    }
    if (g.counter1 & _val)
    {
        sprite = ds_list_find_value(dl_sprites, 1);
    }
    else
    {
        sprite = ds_list_find_value(dl_sprites, 0);
    }
}
else
{
    sprite = ds_list_find_value(dl_sprites, 0);
}
Arm_sprite = 0;
if (behavior)
{
    if (behavior == 3)
    {
        armXScale = 1;
        armYScale = 1;
        Arm_xoff = 9;
        Arm_yoff = 9;
    }
    else
    {
        var _flip;
        if (behavior == 2)
        {
            _flip = -1;
        }
        else
        {
            _flip = 1;
        }
        var _xOff;
        if (behavior == 2)
        {
            _xOff = 0;
        }
        else
        {
            _xOff = 3 * _flip;
        }
        armXScale = -1 * _flip;
        armYScale = -1 * _flip;
        Arm_xoff = -16 * _flip;
        Arm_xoff += _xOff;
        Arm_yoff = -8 + (behavior == 2);
    }
    armXScale *= facing_dir;
    Arm_xoff *= facing_dir;
    if (behavior < 3)
    {
        Arm_sprite = 140;
    }
    else
    {
        Arm_sprite = 370;
    }
}
