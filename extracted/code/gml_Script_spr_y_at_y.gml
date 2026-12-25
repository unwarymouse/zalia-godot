var _ALIGN = 0;
if (argument_count > 2)
{
    _ALIGN = sign(argument[2]);
}
var _y = argument[1];
_y -= ((sprite_get_height(argument[0]) >> 1) - sprite_get_yoffset(argument[0]));
_y -= ((sprite_get_height(argument[0]) >> 1) * _ALIGN);
return _y;
