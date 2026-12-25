var _ARGS = argument_count;
var _arg = 0;
var _OBJECT = argument[_arg++];
var _VERSION = argument[_arg++];
var _XL = argument[_arg++];
var _YT = argument[_arg++];
var _PAL_IDX = -1;
if (_ARGS > _arg)
{
    _PAL_IDX = argument[_arg++];
}
var _SPAWN_DATAKEY = data_spawn_2a("_Platform", _OBJECT, _VERSION, _XL, _YT, _PAL_IDX);
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Direction", sign_(argument[_arg++]));
}
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Start", argument[_arg++]);
}
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Path", argument[_arg++]);
}
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_HSPD", argument[_arg++]);
}
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_VSPD", argument[_arg++]);
}
if (_ARGS > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Width", argument[_arg++]);
}
return _SPAWN_DATAKEY;
