if (!xp_can_draw)
{
    exit;
}
xp_can_draw = 0;
var _x = 1 + (xp > 999) + (xp > 99) + (xp > 9);
_x *= (g.RisingXP_SPR_W >> 1);
_x = drawX - _x;
for (var _i = 3; _i >= 0; _i--)
{
    if (!(xp div power(10, _i)))
    {
        continue;
    }
    var _num = xp % power(10, _i + 1);
    var _digit = _num div power(10, _i);
    _digit = ds_list_find_value(g.dl_rising_xp_spr, _digit);
    draw_sprite_(_digit, 0, _x, yt);
    _x += g.RisingXP_SPR_W;
}
