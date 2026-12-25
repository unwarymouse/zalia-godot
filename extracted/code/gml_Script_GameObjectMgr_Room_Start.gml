show_debug_message(" GameObjectMgr_Room_Start()");
counter = 0;
update_idx = -1;
uIdxSwap_gob = -1;
uIdxSwap_goc = -1;
if (g.mod_destroy_go_on_death)
{
    ds_list_clear(dl_gob1);
    repeat (32)
    {
        ds_list_add(dl_gob1, -4);
    }
    ds_list_clear(dl_goc1);
    repeat (32)
    {
        ds_list_add(dl_goc1, -4);
    }
    ds_list_clear(dl_goc2);
    for (var _i = 5; _i >= 0; _i--)
    {
        ds_list_set(dl_goc2, _i, instance_create(0, 0, ProjectileFriendly));
        with (ds_list_find_value(dl_goc2, _i))
        {
            state = 0;
        }
    }
    ds_list_clear(dl_gob2);
}
else
{
    ds_list_clear(dl_gob1);
    for (var _i = 31; _i >= 0; _i--)
    {
        var _inst = instance_create(0, 0, GameObject);
        ds_list_add(dl_gob1, _inst);
        with (_inst)
        {
            init_vars_go_A();
        }
    }
    ds_list_clear(dl_goc1);
    for (var _i = 0; _i < 32; _i++)
    {
        ds_list_set(dl_goc1, _i, instance_create(0, 0, GameObject));
        with (ds_list_find_value(dl_goc1, _i))
        {
            init_vars_go_A();
        }
    }
    ds_list_clear(dl_goc2);
    for (var _i = 5; _i >= 0; _i--)
    {
        ds_list_set(dl_goc2, _i, instance_create(0, 0, ProjectileFriendly));
        with (ds_list_find_value(dl_goc2, _i))
        {
            state = 0;
        }
    }
    ds_list_clear(dl_gob2);
}
