var _exists = 0;
_exists = variable_instance_exists(id, "dl_pi");
if (_exists)
{
    _exists = !is_undefined(dl_pi);
}
if (_exists)
{
    _exists = ds_exists(dl_pi, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_pi);
}
if (_exists)
{
    dl_pi = undefined;
}
_exists = variable_instance_exists(id, "dl_sprites");
if (_exists)
{
    _exists = !is_undefined(dl_sprites);
}
if (_exists)
{
    _exists = ds_exists(dl_sprites, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_sprites);
}
if (_exists)
{
    dl_sprites = undefined;
}
_exists = variable_instance_exists(id, "dg_hb");
if (_exists)
{
    _exists = !is_undefined(dg_hb);
}
if (_exists)
{
    _exists = ds_exists(dg_hb, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_hb);
}
if (_exists)
{
    dg_hb = undefined;
}
