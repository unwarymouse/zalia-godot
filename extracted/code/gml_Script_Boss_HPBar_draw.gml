if (!state)
{
    exit;
}
if (!HPBar_can_draw)
{
    exit;
}
HPBar_can_draw = 0;
var _X = viewXL() + HPBar_XOFF;
var _Y = viewYT() + HPBar_YOFF;
var _UNITS_EMPTY = HPBar_unit_COUNT - HPBar_units_full;
if (object_index == Ganon2)
{
    _X = viewXL() + HPBar_XPAD;
    _UNITS_EMPTY = HPBar_unit_COUNT - sign(hp);
}
for (var _i = 0; _i < HPBar_unit_COUNT; _i++)
{
    var _color;
    if (_i >= _UNITS_EMPTY)
    {
        _color = HPBar_hp_color;
    }
    else
    {
        _color = p.C_WHT1;
    }
    var _y = _Y + (7 * _i);
    _y += (_i == (HPBar_unit_COUNT - 1));
    draw_sprite_(525, 0, _X, _y, -1, 8, 5, _color);
}
