var _IDX = ShieldHB_IDX;
if (is_cucco)
{
    _IDX = Cucco_ShieldHB_IDX;
}
else if (is_fairy)
{
    _IDX = Fairy_ShieldHB_IDX;
}
if (xScale)
{
    ShieldHB_xoff = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_XOFF_RIGHT);
}
else
{
    ShieldHB_xoff = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_XOFF_LEFT);
}
var _CROUCHING = (!is_cucco && Input.dHeld) || (is_cucco && Cucco_crouching_state);
if (!_CROUCHING)
{
    ShieldHB_yoff = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_YOFF_STAND);
}
else
{
    ShieldHB_yoff = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_YOFF_CROUCH);
}
if (!_CROUCHING)
{
    ShieldHB_h = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_H1);
}
else
{
    ShieldHB_h = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_H2);
}
ShieldHB_w = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_W1);
ShieldHB_collidable = 1;
if (is_cucco)
{
    ShieldHB_collidable = 0;
    ShieldHB_w = 0;
    ShieldHB_h = 0;
}
update_shield_hb();
if (is_cucco && attack_bits & 3)
{
    ShieldHB_collidable = 1;
    if (!_CROUCHING)
    {
        ShieldHB_h = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_H1);
    }
    else
    {
        ShieldHB_h = ds_grid_get(dg_ShieldHB, _IDX, ShieldHB_IDX_H2);
    }
    ShieldHB_w = 12;
    ShieldHB_x = 4 + (ShieldHB_w >> 1);
    ShieldHB_x = x + (ShieldHB_x * xScale);
    ShieldHB_x -= (ShieldHB_w >> 1);
    ShieldHB_y = yt + ShieldHB_yoff;
}
