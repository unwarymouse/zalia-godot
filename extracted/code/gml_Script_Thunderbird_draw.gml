if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
draw_sprite_(337, 0, drawX, drawY + Wings_yoff, -1, xScale);
draw_sprite_(338, 0, drawX, drawY + (Wings_yoff << 1), -1, xScale);
GO_draw_sprite(334);
GO_draw_sprite(Face_sprite);
pal_swap_reset();
