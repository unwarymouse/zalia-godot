argument0 = tile_layer_find(argument0, argument1, argument2);
if (argument0 + 1)
{
    argument0 = ((tile_get_top(argument0) >> 3) << 4) | (tile_get_left(argument0) >> 3);
}
return argument0;
