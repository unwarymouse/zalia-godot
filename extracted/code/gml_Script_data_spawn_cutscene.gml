var _ARGS = argument_count;
var _arg = 0;
var _OBJ = argument[_arg++];
var _VER = argument[_arg++];
var _X = argument[_arg++];
var _Y = argument[_arg++];
var _PAL_IDX = -1;
if (_ARGS > _arg)
{
    _PAL_IDX = argument[_arg++];
}
var _count = val(ds_map_find_value(g.dm_spawn, rm_name + "_CutScene" + "_Count")) + 1;
ds_map_set(g.dm_spawn, rm_name + "_CutScene" + "_Count", _count);
var _SPAWN_DATAKEY = rm_name + "_CutScene" + hex_str(_count);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Object", _OBJ);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Version", _VER);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_x", _X);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_y", _Y);
ds_map_set(g.dm_spawn, _SPAWN_DATAKEY + "_Palette" + "_Idx", _PAL_IDX);
var _DK = _SPAWN_DATAKEY + "_Data";
_count = 1;
for (var _i = _arg; _i < _ARGS; _i++)
{
    ds_map_set(g.dm_spawn, _DK + hex_str(_count++), argument[_arg++]);
}
return _SPAWN_DATAKEY;
