var _exists = 0;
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
_exists = variable_instance_exists(id, "dg_restart");
if (_exists)
{
    _exists = !is_undefined(dg_restart);
}
if (_exists)
{
    _exists = ds_exists(dg_restart, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_restart);
}
if (_exists)
{
    dg_restart = undefined;
}
