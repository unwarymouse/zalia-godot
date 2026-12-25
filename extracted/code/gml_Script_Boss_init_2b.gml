if (argument0 == -1)
{
    argument0 = (arena_w >> 1) - ((arena_w >> 1) - abs(x - arena_x));
}
var _DIR = sign_(global.pc.x < arena_x);
set_xy(id, arena_x + (argument0 * _DIR), y);
