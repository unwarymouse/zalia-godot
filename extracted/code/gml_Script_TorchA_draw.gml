if (!can_draw_self)
{
    exit;
}
GO_draw_sprite(sprite, palidx);
if (is_lit)
{
    draw_sprite_(FIRE_SPR, 0, drawX, drawY + FIRE_YOFF, FIRE_PI, fire_xscale);
}
