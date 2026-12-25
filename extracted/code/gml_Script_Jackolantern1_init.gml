var _depth = 159;
can_draw_self = 1;
state = 1;
if (ver == 1 && !global.Halloween1_enabled)
{
    can_draw_self = 0;
    state = 0;
    var _i = ds_list_size(g.dl_niao) - 1;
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
scr_draw = 1345;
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
        _depth = val(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "03"));
    }
}
var _SPR = 633;
switch (ver)
{
    case 1:
        GO_sprite_init(_SPR);
        break;
}
GO_depth_init(_depth);
GO_init_palidx(global.PI_MOB_ORG);
sdm("Jackolantern1_init().  xl $" + hex_str(xl) + ", yt $" + hex_str(yt));
