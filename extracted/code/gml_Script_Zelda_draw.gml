if (!can_draw_self)
{
    exit;
}
if (global.RandoHints_enabled && RandoHint_hint_num)
{
    draw_text_(x - 4, yt + RandoHint_ytoff, "?");
}
GO_draw_sprite(sprite, palidx);
