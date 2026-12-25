var _count = 1;
var _DATAKEY = rm_name + argument[0] + hex_str(_count++);
while (!is_undefined(ds_map_find_value(g.dm_spawn, _DATAKEY + "_obj_idx")))
{
    _DATAKEY = rm_name + argument[0] + hex_str(_count++);
}
var _arg = 1;
ds_map_set(g.dm_spawn, _DATAKEY + "_obj_idx", argument[_arg++]);
ds_map_set(g.dm_spawn, _DATAKEY + "_version", argument[_arg++]);
ds_map_set(g.dm_spawn, _DATAKEY + "_x", argument[_arg++]);
ds_map_set(g.dm_spawn, _DATAKEY + "_y", argument[_arg++]);
var _PAL_IDX = -1;
if (argument_count > _arg)
{
    _PAL_IDX = argument[_arg++];
}
if (_PAL_IDX + 1)
{
    ds_map_set(g.dm_spawn, _DATAKEY + "_pal_idx", _PAL_IDX);
}
_count = 1;
for (var _i = _arg; _i < argument_count; _i++)
{
    ds_map_set(g.dm_spawn, _DATAKEY + "_Data" + hex_str(_count++), argument[_arg++]);
}
return _DATAKEY;
