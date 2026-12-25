var _mapkey = argument0;
var _str = " ";
_str += ("mapkey '" + _mapkey + "'" + ", ");
_str += ("Spawn Permission " + string(ds_map_find_value(g.dm_spawn, _mapkey + "_Spawn_Permission")) + ", ");
_str += ("x $" + hex_str(ds_map_find_value(g.dm_spawn, _mapkey + "_x")) + " ");
_str += ("def x $" + hex_str(ds_map_find_value(g.dm_spawn, _mapkey + "_x" + "_Default")) + ", ");
_str += ("y $" + hex_str(ds_map_find_value(g.dm_spawn, _mapkey + "_y")) + " ");
_str += ("def y $" + hex_str(ds_map_find_value(g.dm_spawn, _mapkey + "_y" + "_Default")) + ", ");
show_debug_message(_str);
