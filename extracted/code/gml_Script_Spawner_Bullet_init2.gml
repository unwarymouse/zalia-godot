projectile_OBJ = 233;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
if (ver == 1)
{
    facing_dir = 1;
}
if (ver == 2)
{
    facing_dir = -1;
}
dg_SPEEDS = ds_grid_create(8, 2);
ds_grid_set(dg_SPEEDS, 0, 0, 6);
ds_grid_set(dg_SPEEDS, 0, 1, 22);
ds_grid_set(dg_SPEEDS, 1, 0, 10);
ds_grid_set(dg_SPEEDS, 1, 1, 20);
ds_grid_set(dg_SPEEDS, 2, 0, 13);
ds_grid_set(dg_SPEEDS, 2, 1, 19);
ds_grid_set(dg_SPEEDS, 3, 0, 15);
ds_grid_set(dg_SPEEDS, 3, 1, 17);
ds_grid_set(dg_SPEEDS, 4, 0, 17);
ds_grid_set(dg_SPEEDS, 4, 1, 15);
ds_grid_set(dg_SPEEDS, 5, 0, 18);
ds_grid_set(dg_SPEEDS, 5, 1, 14);
ds_grid_set(dg_SPEEDS, 6, 0, 19);
ds_grid_set(dg_SPEEDS, 6, 1, 13);
ds_grid_set(dg_SPEEDS, 7, 0, 19);
ds_grid_set(dg_SPEEDS, 7, 1, 11);
