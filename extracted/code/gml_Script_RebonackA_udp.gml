can_draw_self = phase == 1 || phase == 2;
var _idx = Turn_timer >> 2;
if (!facing_dir)
{
    _idx += 8;
}
Front_xoff = str_hex(XOFF_DATA, _idx);
Front_xoff -= ((Front_xoff & 128) << 1);
_idx = Turn_timer >> 2;
if (facing_dir)
{
    _idx += 8;
}
Back_xoff = str_hex(XOFF_DATA, _idx);
Back_xoff -= ((Back_xoff & 128) << 1);
if (behavior)
{
    Back_sprite = Back_SPRITE2;
}
else
{
    Back_sprite = Back_SPRITE1;
}
if (behavior)
{
    Rider_sprite = 0;
}
else
{
    Rider_sprite = Rider_SPRITE;
}
Rider_yoff = (g.counter1 & 16) >> 4;
_idx = Turn_timer >> 2;
if (!facing_dir)
{
    _idx += 8;
}
SwordHB_xoff = str_hex(XOFF_DATA, _idx);
SwordHB_xoff -= ((SwordHB_xoff & 128) << 1);
if (facing_dir)
{
    SwordHB_xoff += 15;
}
SwordHB_xoff += g.HB_ADJ_X;
SwordHB_yoff = 25 + g.HB_ADJ_Y;
