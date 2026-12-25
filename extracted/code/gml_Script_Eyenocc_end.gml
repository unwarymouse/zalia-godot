var _exists = 0;
_exists = variable_instance_exists(id, "dm");
if (_exists)
{
    _exists = !is_undefined(dm);
}
if (_exists)
{
    _exists = ds_exists(dm, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm);
}
if (_exists)
{
    dm = undefined;
}
