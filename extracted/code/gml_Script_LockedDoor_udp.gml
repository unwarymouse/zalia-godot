can_draw_self = 1;
switch (ver)
{
    case 1:
        sprite = SPR_1A;
        break;
    case 2:
        sprite = SPR_1B;
        break;
    case 3:
        sprite = SPR_1B;
        break;
}
xScale = 1;
openYOff = YOFF;
if (counter)
{
    openYOff -= counter;
}
