if (argument0 >= 0 && argument1 >= 0 && (argument0 >> 3) < global.dg_solid_w && (argument1 >> 3) < global.dg_solid_h)
{
    return ds_grid_get(global.dg_solid, argument0 >> 3, argument1 >> 3);
}
return 0;
