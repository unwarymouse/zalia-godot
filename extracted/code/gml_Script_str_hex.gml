if (!is_string(argument[0]))
{
    return 0;
}
var _LEN = string_length(argument[0]);
if (!_LEN)
{
    return 0;
}
if (argument_count > 1)
{
    if (_LEN & 1)
    {
        argument[0] = "0" + argument[0];
        _LEN++;
    }
    argument[1] = clamp(argument[1], 0, (_LEN >> 1) - 1);
    argument[0] = string_copy(argument[0], (argument[1] << 1) + 1, 2);
    _LEN = 2;
}
else if (_LEN > 8)
{
    argument[0] = string_copy(argument[0], _LEN - 7, 8);
    _LEN = 8;
}
var _return = 0;
for (var _i = 1; _i <= _LEN; _i++)
{
    _return = _return << 4;
    _return |= max(0, string_pos(string_char_at(argument[0], _i), "0123456789ABCDEF") - 1);
}
return _return;
