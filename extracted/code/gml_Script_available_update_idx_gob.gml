with (g.go_mgr)
{
    var _COUNT = min(argument0, ds_list_size(dl_gob1));
    for (var _i = 0; _i < _COUNT; _i++)
    {
        if (!instance_exists(ds_list_find_value(dl_gob1, _i)))
        {
            ds_list_set(dl_gob1, _i, -4);
        }
        if (ds_list_find_value(dl_gob1, _i) == -4)
        {
            return _i;
        }
        if (!ds_list_find_value(dl_gob1, _i).state)
        {
            return _i;
        }
    }
}
return -1;
