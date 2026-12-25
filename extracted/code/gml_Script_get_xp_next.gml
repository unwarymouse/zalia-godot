switch (argument0)
{
    case 0:
        return ds_grid_get(f.dg_xp_next, argument0, f.level_atk);
        break;
    case 1:
        return ds_grid_get(f.dg_xp_next, argument0, f.level_mag);
        break;
    case 2:
        return ds_grid_get(f.dg_xp_next, argument0, f.level_lif);
        break;
}
return 9999;
