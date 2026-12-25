var _arg = 0;
var _OBJVER = argument[_arg++];
var _REACT_BODY = -1;
if (argument_count > _arg)
{
    _REACT_BODY = argument[_arg++];
}
var _REACT_SHIELD = -1;
if (argument_count > _arg)
{
    _REACT_SHIELD = argument[_arg++];
}
if (_REACT_BODY >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactBody", _REACT_BODY);
}
if (_REACT_SHIELD >= 0)
{
    ds_map_set(g.dm_go_prop, _OBJVER + "_ReactShield", _REACT_SHIELD);
}
