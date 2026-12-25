if (g.canDrawSprOutline)
{
    if (g.canDrawSprOutline & 1)
    {
        drawSprOutline(drawX, drawY, sprite, 65535, 1);
    }
    else
    {
        draw_sprite_index_outline();
    }
}
