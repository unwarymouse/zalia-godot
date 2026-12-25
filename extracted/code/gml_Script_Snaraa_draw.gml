if (!can_draw_self)
{
    exit;
}
if (sub_state == SUB_STATE_IDLE || sub_state == SUB_STATE_AGRO)
{
    draw_rect(background_colour, xl, yt, ww, hh);
}
GO_draw_sprite(sprite, palidx);
if (sprite == SPR_3)
{
    draw_point_colour(drawX + ((1 + !xScale) * xScale), drawY - 2, get_pal_color(p.pal_rm_curr, palidx, "W"));
}
