if (!can_draw_self)
{
    exit;
}
pal_swap_set(global.palette_image, palidx);
var _i = fireball_count - 1;
while (_i >= 0)
{
    var _x = spawn_xl + round(lengthdir_x(_i << 3, angle));
    var _y = spawn_yt + round(lengthdir_y(_i << 3, angle));
    draw_sprite_(SPR_A, 0, _x, _y, -1, xScale, yScale, 16777215, 1, rotation);
    _i--;
}
pal_swap_reset();
if (!g.DevTools_state)
{
    exit;
}
if (!g.can_draw_hb)
{
    exit;
}
if (!BodyHB_can_draw)
{
    exit;
}
BodyHB_can_draw = 0;
_i = fireball_count - 1;
while (_i >= 0)
{
    var _x = spawn_xl + round(lengthdir_x(_i << 3, angle));
    var _y = spawn_yt + round(lengthdir_y(_i << 3, angle));
    drawPointCross(_x, _y);
    _i--;
}
