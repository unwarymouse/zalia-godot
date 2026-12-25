var _exists = variable_instance_exists(id, "dl_curtain_tsrc");
if (_exists)
{
    _exists = !is_undefined(dl_curtain_tsrc);
}
if (_exists)
{
    _exists = ds_exists(dl_curtain_tsrc, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_curtain_tsrc);
}
if (_exists)
{
    dl_curtain_tsrc = undefined;
}
_exists = variable_instance_exists(id, "dg_curtain");
if (_exists)
{
    _exists = !is_undefined(dg_curtain);
}
if (_exists)
{
    _exists = ds_exists(dg_curtain, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_curtain);
}
if (_exists)
{
    dg_curtain = undefined;
}
_exists = variable_instance_exists(id, "dg_CREDITS");
if (_exists)
{
    _exists = !is_undefined(dg_CREDITS);
}
if (_exists)
{
    _exists = ds_exists(dg_CREDITS, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_CREDITS);
}
if (_exists)
{
    dg_CREDITS = undefined;
}
