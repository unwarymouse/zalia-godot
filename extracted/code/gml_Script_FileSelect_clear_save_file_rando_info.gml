var _FILE_NUM = argument[0];
var _DATAKEY1 = "_Save_File" + hex_str(_FILE_NUM);
var _datakey = _DATAKEY1 + "_Rando" + "_Settings";
if (!is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey)))
{
    ds_map_delete(SaveFileRandoInfo_dm, _datakey);
}
_datakey = _DATAKEY1 + "_Surface";
if (!is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey)))
{
    if (surface_exists(ds_map_find_value(SaveFileRandoInfo_dm, _datakey)))
    {
        surface_free(ds_map_find_value(SaveFileRandoInfo_dm, _datakey));
    }
    ds_map_delete(SaveFileRandoInfo_dm, _datakey);
}
