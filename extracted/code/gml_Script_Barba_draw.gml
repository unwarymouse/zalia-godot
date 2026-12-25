if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
var _i = Segment_COUNT - 1;
while (_i > 0)
{
    draw_sprite_(Segment_SPRITE, 0, drawX + ds_list_find_value(dl_xoff, _i), drawY + (_i << 4), -1, xScale);
    _i--;
}
draw_sprite_(Head_sprite, 0, drawX + ds_list_find_value(dl_xoff, 0), drawY, -1, xScale);
pal_swap_reset();
