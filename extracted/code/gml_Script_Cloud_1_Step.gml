if (!can_move)
{
    exit;
}
if (hspd == 0)
{
    exit;
}
for (var _i = 0; _i < CLOUD_COUNT; _i++)
{
    ds_grid_set_post(dg_cloud, _i, 3, ds_grid_get(dg_cloud, _i, 3) - 1);
    if (ds_grid_get(dg_cloud, _i, 3))
    {
        continue;
    }
    else
    {
        ds_grid_set(dg_cloud, _i, 3, ds_grid_get(dg_cloud, _i, 2));
    }
    ds_grid_set(dg_cloud, _i, 0, ds_grid_get(dg_cloud, _i, 0) + hspd);
    if (abs(ds_grid_get(dg_cloud, _i, 0) - ds_grid_get(dg_cloud, _i, 7)) >= DIST1)
    {
        ds_grid_set(dg_cloud, _i, 0, ds_grid_get(dg_cloud, _i, 0) + (-sign(hspd) * DIST1));
    }
}
