with (argument0)
{
    if (vspd & 128)
    {
        return 0;
    }
    var _DIST = argument1 & 7;
    if (_DIST < 4)
    {
        return 1;
    }
    else if (uses_vspd_sub)
    {
        if ((_DIST - 1) <= (vspd >> 4))
        {
            return 1;
        }
    }
    else if ((_DIST - 1) <= vspd)
    {
        return 1;
    }
}
return 0;
