if (!can_draw_self)
{
    exit;
}
var _ROT = 0;
if (ver & VER_BIT_CLNG)
{
    _ROT = rotation * 90;
}
pal_swap_set(global.palette_image, palidx);
if (ver & VER_BIT_GIAN)
{
    draw_sprite_(SPR_GIAN_A, 0, drawX - 8, drawY - 8, -1, 1);
    draw_sprite_(SPR_GIAN_B, 0, drawX - 8, drawY + 8, -1, 1);
    draw_sprite_(SPR_GIAN_A, 0, drawX + 8, drawY - 8, -1, -1);
    draw_sprite_(SPR_GIAN_B, 0, drawX + 8, drawY + 8, -1, -1);
}
else
{
    draw_sprite_(spr_aura, 0, drawX, drawY, -1, xScale, yScale);
    draw_sprite_(spr_skul, 0, drawX, drawY, -1, xScale, yScale, 16777215, 1, _ROT);
}
pal_swap_reset();
