if (is_string(argument0))
{
    return string_repeat("0", 6 - string_length(argument0)) + argument0;
}
var _return = "";
for (var _i = 2; _i >= 0; _i--)
{
    var _byte = argument0 >> (_i << 3);
    _byte &= 255;
    _return += hex_str(_byte);
}
return _return;
