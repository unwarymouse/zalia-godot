if (!BodyHB_idx)
{
    BodyHB_can_draw = BodyHB_idx != -2;
    exit;
}
if (is_ancestor(object_index, 229))
{
    BodyHB_can_draw = 1;
}
else
{
    BodyHB_can_draw = state == state_NORMAL;
}
BodyHB_xoff = ds_grid_get(g.dg_BODY_HB, BodyHB_idx, 0);
BodyHB_yoff = ds_grid_get(g.dg_BODY_HB, BodyHB_idx, 1);
BodyHB_w = ds_grid_get(g.dg_BODY_HB, BodyHB_idx, 2);
BodyHB_h = ds_grid_get(g.dg_BODY_HB, BodyHB_idx, 3);
BodyHB_r = ds_grid_get(g.dg_BODY_HB, BodyHB_idx, 4);
update_body_hb();
