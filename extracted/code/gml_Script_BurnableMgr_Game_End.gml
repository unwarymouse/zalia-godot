var _exists = 0;
_exists = variable_instance_exists(id, "dg_RmTile_Burnable");
if (_exists)
{
    _exists = !is_undefined(dg_RmTile_Burnable);
}
if (_exists)
{
    _exists = ds_exists(dg_RmTile_Burnable, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_RmTile_Burnable);
}
if (_exists)
{
    dg_RmTile_Burnable = undefined;
}
_exists = variable_instance_exists(id, "dg_RmTile_Burnable_def");
if (_exists)
{
    _exists = !is_undefined(dg_RmTile_Burnable_def);
}
if (_exists)
{
    _exists = ds_exists(dg_RmTile_Burnable_def, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_RmTile_Burnable_def);
}
if (_exists)
{
    dg_RmTile_Burnable_def = undefined;
}
_exists = variable_instance_exists(id, "dg_Burnable");
if (_exists)
{
    _exists = !is_undefined(dg_Burnable);
}
if (_exists)
{
    _exists = ds_exists(dg_Burnable, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_Burnable);
}
if (_exists)
{
    dg_Burnable = undefined;
}
