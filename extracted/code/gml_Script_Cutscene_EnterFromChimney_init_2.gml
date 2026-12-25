scr_step = 1257;
CLM = xl >> 3;
ROW = yt >> 3;
var _EXIT_NAME = g.rm_name + "00";
if (!is_undefined(dk_spawn))
{
    _EXIT_NAME = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01"), _EXIT_NAME);
}
Exit_inst = -4;
with (Exit)
{
    if (exitName == _EXIT_NAME)
    {
        other.Exit_inst = id;
        break;
    }
}
if (Exit_inst != g.exit_enter)
{
    instance_destroy();
}
