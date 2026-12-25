if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
if (Web_can_draw)
{
    var _i = ds_list_size(dl_Web_y) - 1;
    while (_i >= 0)
    {
        draw_sprite_(142, 0, drawX, ds_list_find_value(dl_Web_y, _i));
        _i--;
    }
}
GO_draw_sprite(sprite);
pal_swap_reset();
