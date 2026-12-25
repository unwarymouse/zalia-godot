can_draw_self = 1;
xScale = 1;
if (is_idle)
{
    if (g.counter1 & 4)
    {
        GO_set_sprite(id, SPR_NORM);
    }
    else
    {
        GO_set_sprite(id, SPR_SQSH);
    }
}
else if (counter & 12)
{
    GO_set_sprite(id, SPR_NORM);
}
else
{
    GO_set_sprite(id, SPR_BALL);
}
if (sprite == SPR_SQSH)
{
    spr_eyes = SPR_EYE2;
}
else
{
    spr_eyes = SPR_EYE1;
}
if (sprite == SPR_BALL)
{
    eyes_yoff = -2;
}
else
{
    eyes_yoff = 0;
}
