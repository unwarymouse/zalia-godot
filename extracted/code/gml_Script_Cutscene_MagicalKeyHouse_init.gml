Cutscene_init();
scr_step = 1254;
CLM = xl >> 3;
ROW = yt >> 3;
if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01")))
{
    depth = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01");
}
else
{
    depth = 176;
}
