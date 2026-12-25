if (!argument[0])
{
    exit;
}
if (argument_count < 8)
{
    exit;
}
var _IS_PAL_SWAP = argument_count > 8 && argument[8] && argument[8] < global.palette_image_w;
if (_IS_PAL_SWAP)
{
    pal_swap_set(global.palette_image, argument[8]);
}
switch (argument_count)
{
    case 8:
        draw_sprite_part(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7]);
        exit;
        break;
    case 9:
        draw_sprite_part(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7]);
        break;
    case 10:
        draw_sprite_part_ext(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7], argument[9], 1, c_white, 1);
        break;
    case 11:
        draw_sprite_part_ext(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7], argument[9], argument[10], c_white, 1);
        break;
    case 12:
        draw_sprite_part_ext(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7], argument[9], argument[10], argument[11], 1);
        break;
    case 13:
        draw_sprite_part_ext(argument[0], argument[1], argument[2], argument[3], argument[4], argument[5], argument[6], argument[7], argument[9], argument[10], argument[11], argument[12]);
        break;
}
if (_IS_PAL_SWAP)
{
    pal_swap_reset();
}
