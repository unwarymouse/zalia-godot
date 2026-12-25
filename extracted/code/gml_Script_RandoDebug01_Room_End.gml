show_debug_message("");
show_debug_message("RandoDebug01_Room_End()");
show_debug_message("");
var _exists = 0;
_exists = variable_instance_exists(id, "dl_seeds");
if (_exists)
{
    _exists = !is_undefined(dl_seeds);
}
if (_exists)
{
    _exists = ds_exists(dl_seeds, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_seeds);
}
if (_exists)
{
    dl_seeds = undefined;
}
_exists = variable_instance_exists(id, "dm_settings");
if (_exists)
{
    _exists = !is_undefined(dm_settings);
}
if (_exists)
{
    _exists = ds_exists(dm_settings, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_settings);
}
if (_exists)
{
    dm_settings = undefined;
}
_exists = variable_instance_exists(id, "dm_allkey");
if (_exists)
{
    _exists = !is_undefined(dm_allkey);
}
if (_exists)
{
    _exists = ds_exists(dm_allkey, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_allkey);
}
if (_exists)
{
    dm_allkey = undefined;
}
_exists = variable_instance_exists(id, "dm_LOCATIONS_COPY");
if (_exists)
{
    _exists = !is_undefined(dm_LOCATIONS_COPY);
}
if (_exists)
{
    _exists = ds_exists(dm_LOCATIONS_COPY, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_LOCATIONS_COPY);
}
if (_exists)
{
    dm_LOCATIONS_COPY = undefined;
}
