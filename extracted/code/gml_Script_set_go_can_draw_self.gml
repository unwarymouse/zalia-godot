with (global.pc)
{
    if (state)
    {
        can_draw_self = argument0;
    }
    else
    {
        can_draw_self = 0;
    }
    SwordHB_can_draw = 0;
    SwordHB2_can_draw = 0;
    SCS_can_draw = 0;
}
for (_i = 0; _i < 32; _i++)
{
    if (ds_list_find_value(g.go_mgr.dl_gob1, _i) + 1)
    {
        with (ds_list_find_value(g.go_mgr.dl_gob1, _i))
        {
            if (!state)
            {
                can_draw_self = 0;
            }
            else if (!can_draw_self_exception)
            {
                can_draw_self = argument0;
            }
        }
    }
}
for (_i = 0; _i < 32; _i++)
{
    if (ds_list_find_value(g.go_mgr.dl_goc1, _i) + 1)
    {
        with (ds_list_find_value(g.go_mgr.dl_goc1, _i))
        {
            if (!state)
            {
                can_draw_self = 0;
            }
            else if (!can_draw_self_exception)
            {
                can_draw_self = argument0;
            }
        }
    }
}
for (_i = 0; _i < 6; _i++)
{
    if (ds_list_find_value(g.go_mgr.dl_goc2, _i) + 1)
    {
        with (ds_list_find_value(g.go_mgr.dl_goc2, _i))
        {
            if (!state)
            {
                can_draw_self = 0;
            }
            else if (!can_draw_self_exception)
            {
                can_draw_self = argument0;
            }
        }
    }
}
var _i = ds_list_size(g.go_mgr.dl_gob2) - 1;
while (_i >= 0)
{
    if (!is_undefined(ds_list_find_value(g.go_mgr.dl_gob2, _i)) && instance_exists(ds_list_find_value(g.go_mgr.dl_gob2, _i)))
    {
        with (ds_list_find_value(g.go_mgr.dl_gob2, _i))
        {
            if (!state)
            {
                can_draw_self = 0;
            }
            else if (!can_draw_self_exception)
            {
                can_draw_self = argument0;
            }
        }
    }
    _i--;
}
with (GameObject)
{
    if (variable_instance_exists(id, "BodyHB_can_draw"))
    {
        BodyHB_can_draw = 0;
    }
    if (variable_instance_exists(id, "SwordHB_can_draw"))
    {
        SwordHB_can_draw = 0;
    }
    if (variable_instance_exists(id, "ShieldHB_can_draw"))
    {
        ShieldHB_can_draw = 0;
    }
    if (variable_instance_exists(id, "canDrawCSHB"))
    {
        canDrawCSHB = 0;
    }
}
