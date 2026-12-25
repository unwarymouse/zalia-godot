var _arg = 1;
ds_map_set(g.dm_rm, argument[0] + "_xy", argument[_arg++]);
ds_map_set(g.dm_rm, argument[0] + "_version", argument[_arg++]);
ds_map_set(g.dm_rm, argument[0] + "_init", argument[_arg++]);
if (argument_count > _arg)
{
    ds_map_set(g.dm_rm, argument[0] + "_pal_idx", argument[_arg++]);
}
else
{
    ds_map_set(g.dm_rm, argument[0] + "_pal_idx", -1);
}
if (argument_count > _arg)
{
    for (var _i = 0; _i < (argument_count - _arg); _i++)
    {
        ds_map_set(g.dm_rm, argument[0] + "_Data" + hex_str(_i + 1), argument[_arg + _i]);
    }
}
