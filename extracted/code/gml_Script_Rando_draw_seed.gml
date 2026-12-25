var _i = 0;
var _X = argument[_i++];
var _Y = argument[_i++];
var _SEED = argument[_i++];
var _PAD = 4;
if (argument_count > _i)
{
    _PAD = argument[_i++];
}
pal_swap_set(global.palette_image, global.PI_MOB_ORG);
_i = g.RandoSeedChar_COUNT - 1;
while (_i >= 0)
{
    var _x = 8 + _PAD;
    _x *= (g.RandoSeedChar_COUNT - 1 - _i);
    _x = _X + _x;
    var _y = _Y;
    var _idx = (_SEED >> (_i << 2)) & 15;
    draw_sprite_(ds_list_find_value(g.dl_rando_seed_SPRITES, _idx), 0, _x, _y);
    _i--;
}
pal_swap_reset();
