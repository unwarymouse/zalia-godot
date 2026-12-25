var _exists = 0;
if (USE_SURF)
{
    for (var _i = 0; _i < Platform_COUNT; _i++)
    {
        if (!variable_instance_exists(id, "dg_platform") || is_undefined(dg_platform))
        {
            break;
        }
        var _surf = ds_grid_get(dg_platform, _i, SURF_IDX);
        if (!is_undefined(_surf) && surface_exists(_surf))
        {
            surface_free(_surf);
        }
    }
}
else
{
    for (var _i = 0; _i < Platform_COUNT; _i++)
    {
        if (!variable_instance_exists(id, "dg_platform") || is_undefined(dg_platform))
        {
            break;
        }
        if (ds_grid_get(dg_platform, _i, SPR_IDX) && sprite_exists(ds_grid_get(dg_platform, _i, SPR_IDX)))
        {
            sprite_delete(ds_grid_get(dg_platform, _i, SPR_IDX));
        }
    }
}
Kakusu_end();
_exists = variable_instance_exists(id, "dg_platform");
if (_exists)
{
    _exists = !is_undefined(dg_platform);
}
if (_exists)
{
    _exists = ds_exists(dg_platform, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_platform);
}
if (_exists)
{
    dg_platform = undefined;
}
