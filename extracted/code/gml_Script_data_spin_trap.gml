var _arg = 0;
var _OBJECT = argument[_arg++];
var _VERSION = argument[_arg++];
var _X_ANCHOR = argument[_arg++];
var _Y_ANCHOR = argument[_arg++];
var _PAL_IDX = -1;
if (argument_count > _arg)
{
    _PAL_IDX = argument[_arg++];
}
var _SPAWN_DATAKEY = data_spawn_3a(rm_name + "_PRIO", _OBJECT, _VERSION, _X_ANCHOR, _Y_ANCHOR, _PAL_IDX);
if (argument_count > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Length", argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_MoveDir", argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Duration", argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Angle", argument[_arg++] % 360);
}
