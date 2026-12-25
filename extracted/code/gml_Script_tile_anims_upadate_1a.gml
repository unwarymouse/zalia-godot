var _return = 0;
var _DATA1 = ds_map_find_value(g.dm_tile, "_frame" + hex_str(argument[0]));
if (is_undefined(_DATA1))
{
    return _return;
}
var _DATA2 = ds_map_find_value(g.dm_tile, "_frame" + hex_str(argument[1]));
if (is_undefined(_DATA2))
{
    return _return;
}
var _dm_frame1 = json_decode(_DATA1);
var _dm_frame2 = json_decode(_DATA2);
if (_dm_frame1 == -1 || _dm_frame2 == -1)
{
    return _return;
}
var _SOLID1 = val(ds_map_find_value(_dm_frame1, "0_Solid"));
var _SOLID2 = val(ds_map_find_value(_dm_frame2, "0_Solid"));
if (_SOLID1 != _SOLID2)
{
    if (_SOLID1 == 1 || _SOLID2 == 1)
    {
        _return = 1 + (_SOLID1 == 1);
    }
}
ds_map_destroy(_dm_frame1);
_dm_frame1 = undefined;
ds_map_destroy(_dm_frame2);
_dm_frame2 = undefined;
return _return;
