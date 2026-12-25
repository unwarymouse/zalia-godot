argument[3] = sign(argument[3]);
var _LIMIT = 255;
if (argument_count > 4)
{
    _LIMIT = min(abs(argument[4]), 255);
}
if (!_LIMIT)
{
    _LIMIT = 255;
}
var _DEFAULT = -1;
if (argument_count > 5)
{
    _DEFAULT = (argument[2] << 8) | (argument[5] & 255);
}
return find_rc_solid(argument[0] & 15, argument[1], argument[2], argument[3], 0, _LIMIT, _DEFAULT) & 255;
