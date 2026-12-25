var _exists = 0;
_exists = variable_instance_exists(id, "dl_xoff");
if (_exists)
{
    _exists = !is_undefined(dl_xoff);
}
if (_exists)
{
    _exists = ds_exists(dl_xoff, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_xoff);
}
if (_exists)
{
    dl_xoff = undefined;
}
_exists = variable_instance_exists(id, "dg_PITS");
if (_exists)
{
    _exists = !is_undefined(dg_PITS);
}
if (_exists)
{
    _exists = ds_exists(dg_PITS, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_PITS);
}
if (_exists)
{
    dg_PITS = undefined;
}
_exists = variable_instance_exists(id, "dg_PROJ_SPEED");
if (_exists)
{
    _exists = !is_undefined(dg_PROJ_SPEED);
}
if (_exists)
{
    _exists = ds_exists(dg_PROJ_SPEED, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_PROJ_SPEED);
}
if (_exists)
{
    dg_PROJ_SPEED = undefined;
}
