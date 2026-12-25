if (!argument[0])
{
    exit;
}
switch (argument_count)
{
    case 1:
        draw_sprite_(argument[0], 0, drawX, drawY, -1, xScale, yScale);
        break;
    case 2:
        draw_sprite_(argument[0], 0, drawX, drawY, argument[1], xScale, yScale);
        break;
}
