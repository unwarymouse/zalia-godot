var _alpha = 0.4;
if (argument_count > 4)
{
    _alpha = argument[4];
}
argument[0] -= sprite_get_xoffset(argument[2]);
argument[1] -= sprite_get_yoffset(argument[2]);
draw_rect_(argument[3], argument[0], argument[1], sprite_get_width(argument[2]), sprite_get_height(argument[2]), _alpha, 1);
