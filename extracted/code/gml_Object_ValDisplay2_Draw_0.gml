var _str = string(displayVal);
var _gmFix = 1;
var _width = ((8 * string_length(_str)) + (TEXT_X_OFF * 2)) - _gmFix;
var _height = (8 + (TEXT_Y_OFF * 2)) - _gmFix;
var _x = (view_xview[0] + view_wview[0]) - _width - X_OFF;
var _y = view_yview[0] + Y_OFF;
draw_set_colour(c_black);
draw_rectangle(_x, _y, _x + _width, _y + _height, false);
draw_text_(_x + TEXT_X_OFF, _y + TEXT_Y_OFF, _str);
