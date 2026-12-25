if (!can_draw_self)
{
    exit;
}
if (!state)
{
    exit;
}
var _TIME = g.counter1 & 127;
var _sprite = 633;
if (_TIME >= 64)
{
    if (((_TIME - 63) div 21.333333333333332) == 1)
    {
        _sprite = 635;
    }
    else
    {
        _sprite = 634;
    }
}
draw_sprite_(_sprite, 0, x, y);
