var _ALPHA = 1;
if (argument_count > 4)
{
    _ALPHA = argument[4];
}
var _OUTLINE = 0;
if (argument_count > 5)
{
    _OUTLINE = argument[5];
}
draw_set_alpha(_ALPHA);
draw_set_colour(argument[0]);
draw_circle(argument[1] - 1, argument[2] - 1, argument[3], _OUTLINE);
draw_set_alpha(1);
