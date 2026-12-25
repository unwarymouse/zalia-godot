var _i = ds_list_size(g.dl_AREA_NAME) - 1;
while (_i >= 0)
{
    for (var _j = 0; _j < 256; _j++)
    {
        var _rm_name = ds_list_find_value(g.dl_AREA_NAME, _i) + hex_str(_j);
        for (var _k = 0; _k < 2; _k++)
        {
            var _spawn_trigger;
            if (_k)
            {
                _spawn_trigger = "_PRIO";
            }
            else
            {
                _spawn_trigger = "_PRXM";
            }
            _count = val(ds_map_find_value(g.dm_spawn, _rm_name + _spawn_trigger + "_Count"));
            for (var _m = 0; _m < _count; _m++)
            {
                _dk = _rm_name + _spawn_trigger + hex_str(_m);
                ds_map_set(g.dm_spawn, _dk + "_x", val(ds_map_find_value(g.dm_spawn_DEFAULT, _dk + "_x")));
                ds_map_set(g.dm_spawn, _dk + "_y", val(ds_map_find_value(g.dm_spawn_DEFAULT, _dk + "_y")));
                if (ds_map_find_value(g.dm_spawn, _dk + "_Spawn_Permission") != -1)
                {
                    ds_map_set(g.dm_spawn, _dk + "_Spawn_Permission", 1);
                }
            }
        }
        var _count = 1;
        var _dk = _rm_name + "_Challenge" + hex_str(_count++);
        while (!is_undefined(ds_map_find_value(g.dm_spawn, _dk + "_obj_idx")))
        {
            if (is_ancestor(ds_map_find_value(g.dm_spawn, _dk + "_obj_idx"), 269))
            {
                ds_map_set(g.dm_spawn, _dk + "_Direction", val(ds_map_find_value(g.dm_spawn_DEFAULT, _dk + "_Direction")));
            }
            _dk = _rm_name + "_Challenge" + hex_str(_count++);
        }
    }
    _i--;
}
