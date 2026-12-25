if (!argument[0])
{
    argument[0] = 217;
}
with (argument[0])
{
    BodyHB_can_draw = 1;
    var _i = fireball_count - 1;
    while (_i >= 0)
    {
        var _fireball_x = spawn_xl + round(lengthdir_x(_i << 3, angle));
        var _fireball_y = spawn_yt + round(lengthdir_y(_i << 3, angle));
        if (argument_count > 5 && argument[5])
        {
            if (rectInCirc(argument[1], argument[2], argument[5], _fireball_x, _fireball_y, 1, 1))
            {
                return id;
            }
        }
        else if (rectInRect(argument[1], argument[2], argument[3], argument[4], _fireball_x, _fireball_y, 1, 1))
        {
            return id;
        }
        _i--;
    }
}
return -4;
