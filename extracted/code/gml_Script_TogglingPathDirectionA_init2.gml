path_dir = ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction");
var _count = ds_map_find_value(g.dm_spawn, dk_spawn + "_Door" + "_Count");
ds_grid_resize(dg_doors, _count, ds_grid_height(dg_doors));
for (var i = 0; i < _count; i++)
{
    ds_grid_set(dg_doors, i, 0, 0);
    ds_grid_set(dg_doors, i, 1, ds_map_find_value(g.dm_spawn, dk_spawn + "_Door" + hex_str(i + 1) + "_x"));
    ds_grid_set(dg_doors, i, 2, ds_map_find_value(g.dm_spawn, dk_spawn + "_Door" + hex_str(i + 1) + "_y"));
}
