var _COUNT = 255;
if (argument_count > 4)
{
    _COUNT = min(abs(argument[4]), _COUNT);
}
if (!_COUNT)
{
    _COUNT = 255;
}
var _DEFAULT = -1;
if (argument_count > 5)
{
    _DEFAULT = argument[5] & 8386559;
}
var _RC = find_rc_solid(3, argument[0] >> 3, argument[1] >> 3, argument[2], argument[3], _COUNT);
if (_RC >= 0)
{
    var _P = ((_RC & 65280) << 7) | ((argument[1] & 7) << 12);
    _P |= (((_RC & 255) << 3) | ((argument[0] & 7) << 0));
    return _P;
}
return _DEFAULT;
