var _ALPHA = 1;
if (argument_count > 5)
{
    _ALPHA = argument[5];
}
var _OUTLINE = 0;
if (argument_count > 6)
{
    _OUTLINE = argument[6];
}
draw_set_alpha(_ALPHA);
draw_set_colour(argument[0]);
draw_rectangle(argument[1], argument[2], (argument[1] + argument[3]) - 1, (argument[2] + argument[4]) - 1, _OUTLINE);
draw_set_alpha(1);
