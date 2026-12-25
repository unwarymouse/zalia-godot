var _i = ds_list_size(g.go_mgr.dl_gob1) - 1;
while (_i >= 0)
{
    if (!(ds_list_find_value(g.go_mgr.dl_gob1, _i) + 1))
    {
    }
    else
    {
        with (ds_list_find_value(g.go_mgr.dl_gob1, _i))
        {
            if (state)
            {
                GOB_despawn(id);
                state = state_NORMAL;
            }
        }
    }
    _i--;
}
_i = ds_list_size(g.go_mgr.dl_gob2) - 1;
while (_i >= 0)
{
    if (!(ds_list_find_value(g.go_mgr.dl_gob2, _i) + 1))
    {
    }
    else
    {
        with (ds_list_find_value(g.go_mgr.dl_gob2, _i))
        {
            if (state && !is_undefined(dk_spawn))
            {
                ds_map_set(g.dm_spawn, dk_spawn + "_Spawn_Permission", 1);
            }
        }
    }
    _i--;
}
