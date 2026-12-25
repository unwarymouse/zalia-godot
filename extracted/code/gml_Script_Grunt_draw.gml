if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
draw_sprite_(359, 0, drawX + spear_xoff1, drawY + spear_yoff, -1, xScale);
draw_sprite_(360, 0, drawX + spear_xoff2, drawY + spear_yoff, -1, xScale);
GO_draw_sprite(Legs_sprite);
GO_draw_sprite(sprite);
pal_swap_reset();
