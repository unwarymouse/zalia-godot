var _i = ds_list_size(g.go_mgr.dl_goc1) - 1;
while (_i >= 0)
{
    if (!(ds_list_find_value(g.go_mgr.dl_goc1, _i) + 1))
    {
    }
    else
    {
        with (ds_list_find_value(g.go_mgr.dl_goc1, _i))
        {
            state = 0;
            if (g.mod_destroy_go_on_death && !state)
            {
                GO_destroy_1a();
            }
        }
    }
    _i--;
}
