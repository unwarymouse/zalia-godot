if (can_leave_kid)
{
    var _i = ds_grid_width(dg_kids) - 1;
    while (_i >= 0)
    {
        if (!ds_grid_get(dg_kids, _i, 0) || (ds_grid_get(dg_kids, _i, 0) < KID_CUE1 && g.counter1 & (ANIM_SPEED >> 1)))
        {
        }
        else
        {
            draw_sprite_(SPR_KID, 0, ds_grid_get(dg_kids, _i, 1), ds_grid_get(dg_kids, _i, 2), palidx, sign_(!(g.counter1 & ANIM_SPEED)));
        }
        _i--;
    }
}
if (!can_draw_self)
{
    exit;
}
GO_draw_sprite(sprite, palidx);
