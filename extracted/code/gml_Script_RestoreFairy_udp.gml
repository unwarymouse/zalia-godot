can_draw_self = 1;
var _val = (g.counter1 & 56) >> 3;
if (!(_val & 4))
{
    draw_yoff = (_val & 3) + 1;
}
else
{
    draw_yoff = (_val & 3) ^ 3;
}
draw_yoff += 8;
draw_xoff = 0;
GO_set_sprite(id, ds_list_find_value(dl_sprites, sign(g.counter1 & 4)));
facing_dir = 1;
