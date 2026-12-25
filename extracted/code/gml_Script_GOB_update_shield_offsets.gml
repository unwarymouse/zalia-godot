if (!inRange(ShieldHB_idx, 0, ds_grid_width(g.dg_ShieldHB) - 1) && ShieldHB_idx != 255)
{
    exit;
}
if (ShieldHB_idx == 255)
{
    ShieldHB_xoff = BodyHB_xoff;
    ShieldHB_yoff = BodyHB_yoff;
    ShieldHB_w = BodyHB_w;
    ShieldHB_h = BodyHB_h;
}
else
{
    ShieldHB_xoff = ds_grid_get(g.dg_ShieldHB, ShieldHB_idx, !facing_dir);
    ShieldHB_yoff = ds_grid_get(g.dg_ShieldHB, ShieldHB_idx, 2);
    ShieldHB_w = ds_grid_get(g.dg_ShieldHB, ShieldHB_idx, 3);
    ShieldHB_h = ds_grid_get(g.dg_ShieldHB, ShieldHB_idx, 4);
}
