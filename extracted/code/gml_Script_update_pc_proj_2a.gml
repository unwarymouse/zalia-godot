var _i = ds_list_size(g.go_mgr.dl_goc2) - 1;
while (_i >= 0)
{
    if (!ds_list_find_value(g.go_mgr.dl_goc2, _i).state)
    {
    }
    else
    {
        with (ds_list_find_value(g.go_mgr.dl_goc2, _i))
        {
            update_body_hb();
        }
    }
    _i--;
}
