var _return = argument0;
var _len = string_length(argument1);
var _pos = string_pos(argument1, _return);
while (_pos)
{
    _return = string_delete(_return, _pos, _len);
    _pos = string_pos(argument1, _return);
}
return _return;
