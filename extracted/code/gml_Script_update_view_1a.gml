if (argument1)
{
    if (argument2 == argument3)
    {
        return 0;
    }
    var _DIFF = abs(argument2 - argument3);
    _DIFF = round(_DIFF / 5);
    return _DIFF * sign(argument2 - argument3);
}
return argument0;
