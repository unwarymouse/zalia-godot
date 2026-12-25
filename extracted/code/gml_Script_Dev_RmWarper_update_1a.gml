var _DEBUG = 0;
var _RM_NAME = argument0;
ds_list_clear(dl_Rm_ExitIDs);
if (_DEBUG)
{
    sdm("");
}
for (var _i = 0; _i < 5; _i++)
{
    for (var _j = 0; _j < 16; _j++)
    {
        var _exit_id = 8 << _i;
        _exit_id &= 240;
        _exit_id |= (_j & 15);
        var _exit_name = _RM_NAME + hex_str(_exit_id);
        if (is_undefined(ds_map_find_value(g.dm_rm, _exit_name + "_Num")))
        {
            break;
        }
        ds_list_add(dl_Rm_ExitIDs, _exit_id);
        if (_DEBUG)
        {
            sdm(_RM_NAME + ", " + _exit_name + ", _exit_id $" + hex_str(_exit_id));
        }
    }
}
if (_DEBUG)
{
    sdm("");
}
