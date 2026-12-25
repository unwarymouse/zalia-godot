GO_udp_1();
can_draw_self = 1;
var _BEAM = type_bits & BIT_BEM1;
var _FIRE = type_bits & BIT_FIR1;
if (_BEAM)
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
else if (_FIRE)
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 1));
}
else
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
if (_FIRE && g.counter1 & 4)
{
    yScale = -1;
}
else
{
    yScale = 1;
}
if (!_FIRE && g.counter1 & 2)
{
    if (rm_pal_qual_lit())
    {
        palidx_base = global.PI_MOB_BLU;
    }
    else
    {
        palidx_base = global.PI_PC1;
    }
}
else
{
    palidx_base = palidx_def;
}
if (rm_pal_qual_lit())
{
    palidx_base += p.PI_LIT1;
}
else if (!_FIRE)
{
    palidx_base += p.PI_DRK1;
}
palidx = palidx_base;
update_draw_xy();
