switch (argument_count - 5)
{
    case 0:
        draw_sprite_(argument[0], 0, spr_x_at_x(argument[0], argument[1], argument[3]), spr_y_at_y(argument[0], argument[2], argument[4]));
        break;
    case 1:
        draw_sprite_(argument[0], 0, spr_x_at_x(argument[0], argument[1], argument[3]), spr_y_at_y(argument[0], argument[2], argument[4]), argument[5]);
        break;
    case 2:
        draw_sprite_(argument[0], 0, spr_x_at_x(argument[0], argument[1], argument[3]), spr_y_at_y(argument[0], argument[2], argument[4]), argument[5], argument[6]);
        break;
    case 3:
        draw_sprite_(argument[0], 0, spr_x_at_x(argument[0], argument[1], argument[3]), spr_y_at_y(argument[0], argument[2], argument[4]), argument[5], argument[6], argument[7]);
        break;
}
