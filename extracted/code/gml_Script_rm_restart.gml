sdm(" rm_restart()");
if (g.exit_enter)
{
    g.exit_leave = g.exit_enter;
}
else
{
    var _DATAKEY = ds_map_find_value(g.dm_room_history, "_Last_Rm_Datakey");
    if (!is_undefined(_DATAKEY))
    {
        var _REEN = ds_map_find_value(g.dm_room_history, _DATAKEY + "_reen");
        if (!is_undefined(_REEN))
        {
            g.exit_leave = Exit_construct(_REEN);
        }
    }
}
