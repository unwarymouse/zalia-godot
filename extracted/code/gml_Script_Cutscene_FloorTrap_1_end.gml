var _exists = variable_instance_exists(id, "dg_TSRC");
if (_exists)
{
    _exists = !is_undefined(dg_TSRC);
}
if (_exists)
{
    _exists = ds_exists(dg_TSRC, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_TSRC);
}
if (_exists)
{
    dg_TSRC = undefined;
}
