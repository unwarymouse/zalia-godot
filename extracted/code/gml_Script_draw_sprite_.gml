if (!argument[0])
{
    exit;
}
if (argument_count > 4 && argument[4] && argument[4] < global.palette_image_w)
{
    pal_swap_set(global.palette_image, argument[4]);
}
switch (argument_count)
{
    case 1:
        exit;
    case 2:
        exit;
    case 3:
        exit;
    case 4:
        draw_sprite(argument[0], argument[1], argument[2], argument[3]);
        exit;
        break;
    case 5:
        draw_sprite(argument[0], argument[1], argument[2], argument[3]);
        break;
    case 6:
        draw_sprite_ext(argument[0], argument[1], argument[2], argument[3], argument[5], 1, 0, c_white, 1);
        break;
    case 7:
        draw_sprite_ext(argument[0], argument[1], argument[2], argument[3], argument[5], argument[6], 0, c_white, 1);
        break;
    case 8:
        draw_sprite_ext(argument[0], argument[1], argument[2], argument[3], argument[5], argument[6], 0, argument[7], 1);
        break;
    case 9:
        draw_sprite_ext(argument[0], argument[1], argument[2], argument[3], argument[5], argument[6], 0, argument[7], argument[8]);
        break;
    case 10:
        draw_sprite_ext(argument[0], argument[1], argument[2], argument[3], argument[5], argument[6], argument[9], argument[7], argument[8]);
        break;
}
if (argument[4] && argument[4] < global.palette_image_w)
{
    pal_swap_reset();
}
