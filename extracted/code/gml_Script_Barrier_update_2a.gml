ds_grid_set(dg_barrier, 0, 1, 0);
for (var _i = 1; _i < dg_barrier_W; _i++)
{
    if (!ds_grid_get(dg_barrier, _i, 0) && f.crystals & (1 << (_i - 1)))
    {
        ds_grid_set(dg_barrier, 0, 1, _i);
        break;
    }
}
if (!ds_grid_get(dg_barrier, 0, 1) && ds_grid_get(dg_barrier, 0, 0) >= bitCount(f.crystals) && ds_grid_get(dg_barrier, 0, 0) >= val(ds_map_find_value(global.dm_save_file_settings, "_Crystal_Required_Count"), global.RandoDungeonRequirement_MAX))
{
    for (var _i = 1; _i < dg_barrier_W; _i++)
    {
        if (!ds_grid_get(dg_barrier, _i, 0))
        {
            ds_grid_set(dg_barrier, 0, 1, _i);
            break;
        }
    }
}
return ds_grid_get(dg_barrier, 0, 1);
