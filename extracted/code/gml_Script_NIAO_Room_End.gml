var _i = ds_list_size(g.dl_niao) - 1;
while (_i >= 0)
{
    if (ds_list_find_value(g.dl_niao, _i))
    {
        with (ds_list_find_value(g.dl_niao, _i))
        {
            if (!is_undefined(scr_room_end) && script_exists(scr_room_end))
            {
                script_execute(scr_room_end);
            }
        }
        instance_destroy(ds_list_find_value(g.dl_niao, _i));
    }
    ds_list_set(g.dl_niao, _i, 0);
    _i--;
}
