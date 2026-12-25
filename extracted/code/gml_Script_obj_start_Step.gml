if (counter >= DURATION1)
{
    goto_title_rm();
}
else if (counter < 3)
{
    g.surf.draw_clear_color = COLOR1;
}
else
{
    g.surf.draw_clear_color = p.C_BLK1;
}
counter += (1 * global.delta_multiplier);
