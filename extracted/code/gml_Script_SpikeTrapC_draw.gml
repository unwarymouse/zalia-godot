if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
for (var _i = chain_length; _i >= 0; _i--)
{
    var _x = spawn_xl + round(lengthdir_x(_i << 3, angle));
    var _y = spawn_yt + round(lengthdir_y(_i << 3, angle));
    draw_sprite_(CHAIN_SPR, 0, _x, _y);
}
GO_draw_sprite(sprite);
pal_swap_reset();
