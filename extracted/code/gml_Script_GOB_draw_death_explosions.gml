if (!explosion_can_draw_self)
{
    exit;
}
explosion_can_draw_self = 0;
pal_swap_set(global.palette_image, global.PI_MOB_ORG);
for (var _i = 0; _i < explosion_count; _i++)
{
    var _y = explosion_y + (_i << 4);
    draw_sprite_(explosion_sprite, 0, drawX, _y, -1, 1, explosion_yscale);
    draw_sprite_(explosion_sprite, 0, drawX, _y, -1, -1, explosion_yscale);
}
pal_swap_reset();
