var _exists = 0;
_exists = variable_instance_exists(id, "dl_area");
if (_exists)
{
    _exists = !is_undefined(dl_area);
}
if (_exists)
{
    _exists = ds_exists(dl_area, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_area);
}
if (_exists)
{
    dl_area = undefined;
}
_exists = variable_instance_exists(id, "dl_Rm_ExitIDs");
if (_exists)
{
    _exists = !is_undefined(dl_Rm_ExitIDs);
}
if (_exists)
{
    _exists = ds_exists(dl_Rm_ExitIDs, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_Rm_ExitIDs);
}
if (_exists)
{
    dl_Rm_ExitIDs = undefined;
}
_exists = variable_instance_exists(id, "dl_ExitID");
if (_exists)
{
    _exists = !is_undefined(dl_ExitID);
}
if (_exists)
{
    _exists = ds_exists(dl_ExitID, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_ExitID);
}
if (_exists)
{
    dl_ExitID = undefined;
}
