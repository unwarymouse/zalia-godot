var _exists = 0;
_exists = variable_instance_exists(id, "Caution_dl_text");
if (_exists)
{
    _exists = !is_undefined(Caution_dl_text);
}
if (_exists)
{
    _exists = ds_exists(Caution_dl_text, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(Caution_dl_text);
}
if (_exists)
{
    Caution_dl_text = undefined;
}
_exists = variable_instance_exists(id, "Options_dg");
if (_exists)
{
    _exists = !is_undefined(Options_dg);
}
if (_exists)
{
    _exists = ds_exists(Options_dg, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(Options_dg);
}
if (_exists)
{
    Options_dg = undefined;
}
