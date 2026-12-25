argument0 = clamp(argument0, 1, ds_list_size(g.go_mgr.dl_goc1));
for (var _i = 0; _i < argument0; _i++)
{
    if (is_undefined(ds_list_find_value(g.go_mgr.dl_goc1, _i)))
    {
        return _i;
    }
    if (!instance_exists(ds_list_find_value(g.go_mgr.dl_goc1, _i)))
    {
        return _i;
    }
    if (ds_list_find_value(g.go_mgr.dl_goc1, _i) <= 0)
    {
        return _i;
    }
    if (ds_list_find_value(g.go_mgr.dl_goc1, _i) == -4)
    {
        return _i;
    }
    if (!ds_list_find_value(g.go_mgr.dl_goc1, _i).state)
    {
        return _i;
    }
}
return -1;
