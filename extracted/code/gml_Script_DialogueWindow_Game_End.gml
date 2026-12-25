if (surface_exists(WINDOW_FRAME1_SRF))
{
    surface_free(WINDOW_FRAME1_SRF);
}
if (surface_exists(WINDOW_FRAME2_SRF))
{
    surface_free(WINDOW_FRAME2_SRF);
}
var _exists = 0;
_exists = variable_instance_exists(id, "dl_lines_written");
if (_exists)
{
    _exists = !is_undefined(dl_lines_written);
}
if (_exists)
{
    _exists = ds_exists(dl_lines_written, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_lines_written);
}
if (_exists)
{
    dl_lines_written = undefined;
}
_exists = variable_instance_exists(id, "dm_dialogue");
if (_exists)
{
    _exists = !is_undefined(dm_dialogue);
}
if (_exists)
{
    _exists = ds_exists(dm_dialogue, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_dialogue);
}
if (_exists)
{
    dm_dialogue = undefined;
}
_exists = variable_instance_exists(id, "dg_dlg");
if (_exists)
{
    _exists = !is_undefined(dg_dlg);
}
if (_exists)
{
    _exists = ds_exists(dg_dlg, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_dlg);
}
if (_exists)
{
    dg_dlg = undefined;
}
_exists = variable_instance_exists(id, "dg_DIALOGUE_DELAYS");
if (_exists)
{
    _exists = !is_undefined(dg_DIALOGUE_DELAYS);
}
if (_exists)
{
    _exists = ds_exists(dg_DIALOGUE_DELAYS, ds_type_grid);
}
if (_exists)
{
    ds_grid_destroy(dg_DIALOGUE_DELAYS);
}
if (_exists)
{
    dg_DIALOGUE_DELAYS = undefined;
}
