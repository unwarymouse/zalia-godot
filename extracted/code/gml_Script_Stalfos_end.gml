var _exists = 0;
_exists = variable_instance_exists(id, "dl_legs_sprites");
if (_exists)
{
    _exists = !is_undefined(dl_legs_sprites);
}
if (_exists)
{
    _exists = ds_exists(dl_legs_sprites, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_legs_sprites);
}
if (_exists)
{
    dl_legs_sprites = undefined;
}
