can_draw_self = 1;
if (ver == 2 && !global.Halloween1_enabled)
{
    can_draw_self = 0;
    state = 0;
    _i = ds_list_size(g.dl_niao) - 1;
    while (_i >= 0)
    {
        if (!is_undefined(ds_list_find_value(g.dl_niao, _i)) && ds_list_find_value(g.dl_niao, _i) == id)
        {
            ds_list_set(g.dl_niao, _i, -4);
            break;
        }
        _i--;
    }
    instance_destroy();
    exit;
}
scr_draw = 1353;
GO_sprite_init(10);
GO_init_palidx(global.PI_MOB_ORG);
GO_depth_init(159);
if (!is_undefined(dk_spawn))
{
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01")))
    {
        x = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01"));
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02")))
    {
        y = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02"));
    }
    set_xy(id, x, y);
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "03")))
    {
        depth = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "03"));
    }
    GO_depth_init(depth);
}
