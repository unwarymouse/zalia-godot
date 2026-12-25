if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hp)
{
    exit;
}
var _text = hex_str(abs(f.hp));
var _x = drawX - ((8 * string_length(_text)) >> 1);
_x -= (8 * (f.hp < 0));
var _y = drawY - (hh >> 1) - 8 - 2;
if (f.hp < 0)
{
    _text = "-" + _text;
}
draw_text_(_x, _y, _text);
