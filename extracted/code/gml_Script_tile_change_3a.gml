if (!argument6)
{
    var _TILE_ID = tile_layer_find(argument5, argument3, argument4);
    if (tile_exists(_TILE_ID))
    {
        tile_delete(_TILE_ID);
    }
    if (argument6 < 0)
    {
        return _TILE_ID;
    }
}
argument0 = clamp(argument0 & 24, 8, 16);
var _TS_X = ((argument2 >> 0) & 15) << ((argument0 >> 3) + 2);
var _TS_Y = ((argument2 >> 4) & 15) << ((argument0 >> 3) + 2);
return tile_add(argument1, _TS_X, _TS_Y, argument0, argument0, argument3, argument4, argument5);
