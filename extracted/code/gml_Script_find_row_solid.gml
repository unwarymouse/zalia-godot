argument[3] = sign(argument[3]);
var _LIMIT = 255;
if (argument_count > 4)
{
    _LIMIT = min(abs(argument[4]), _LIMIT);
}
if (!_LIMIT)
{
    _LIMIT = 255;
}
var _DEFAULT = -1;
if (argument_count > 5)
{
    _DEFAULT = (argument[5] << 8) | (argument[1] & 255);
}
var _return = find_rc_solid(argument[0] & 15, argument[1], argument[2], 0, argument[3], _LIMIT, _DEFAULT);
return (_return >> 8) & 255;
