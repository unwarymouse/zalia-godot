if (argument_count < 2)
{
    exit;
}
var _DATAKEY = argument[0] + "_REFLECT" + "_Vulnerable";
for (var _i = 1; _i < argument_count; _i++)
{
    ds_map_set(g.dm_go_prop, _DATAKEY + hex_str(_i), argument[_i]);
    ds_map_set(g.dm_go_prop, _DATAKEY + argument[_i], 1);
}
