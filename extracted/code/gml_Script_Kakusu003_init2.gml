body_type = 1;
eyes_type = 2;
HP_IDX = ds_list_size(g.dl_HP) - 1;
hp_idx = HP_IDX;
is_idle = 1;
drop_dist = 128;
if (!is_undefined(dk_spawn))
{
    drop_dist = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Distance"), drop_dist);
}
Kakusu_init2();
