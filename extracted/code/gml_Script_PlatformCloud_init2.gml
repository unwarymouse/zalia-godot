solid_type = 2;
if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01")))
{
    _CloudMid_CNT = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + "01");
}
CLMS = CLMS_MIN + (_CloudMid_CNT << 1);
CLMS = clamp(CLMS, CLMS_MIN, CLMS_MAX);
