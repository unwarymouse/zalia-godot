if (!can_draw_self)
{
    exit;
}
if (!Segment_CanDraw_cnt)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
var _y = (GROUND_Y - 4) + draw_yoff;
var _i = ds_grid_width(dg_segments) - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_segments, _i, IDX_STATE))
    {
    }
    else
    {
        var _x = drawX;
        draw_sprite_(ds_grid_get(dg_segments, _i, IDX_SPR), 0, _x, _y, -1, ds_grid_get(dg_segments, _i, IDX_XSCALE));
        _y -= 8;
    }
    _i--;
}
pal_swap_reset();
