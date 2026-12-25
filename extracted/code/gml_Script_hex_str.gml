if (is_string(argument[0]))
{
    return argument[0];
}
argument[0] &= 4294967295;
if (argument_count > 1)
{
    argument[1] = clamp(argument[1], 1, 8);
}
if (argument[0] == 0)
{
    if (argument_count > 1)
    {
        return string_repeat("0", argument[1]);
    }
    return "00";
}
var _return = "";
while (argument[0] != 0)
{
    _return = string_char_at("0123456789ABCDEF", (argument[0] & 15) + 1) + _return;
    argument[0] = argument[0] >> 4;
}
if (argument_count > 1)
{
    var _LEN = string_length(_return);
    if (_LEN != argument[1])
    {
        if (_LEN < argument[1])
        {
            _return = string_repeat("0", argument[1] - _LEN) + _return;
        }
        else
        {
            _return = string_copy(_return, (argument[1] - _LEN) + 1, argument[1]);
        }
    }
}
else if (string_length(_return) & 1)
{
    _return = "0" + _return;
}
return _return;
