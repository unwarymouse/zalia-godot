if (!can_draw_self)
{
    exit;
}
var _PI = palidx;
if (Eye_state == Eye_state_CLOSED)
{
    _PI = global.PI_GUI2;
}
GameObject_draw_1a(sprite, _PI);
if (Pupil_can_draw)
{
    draw_sprite_(525, 0, Pupil_xl, Pupil_yt, -1, 2, Pupil_h, p.C_BLK1);
}
