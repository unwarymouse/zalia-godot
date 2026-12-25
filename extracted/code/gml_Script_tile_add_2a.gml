var _TILE_ID = tile_add_(argument[3], ((argument[4] >> 0) & 15) << 3, ((argument[4] >> 4) & 15) << 3, 8, 8, argument[1], argument[2], argument[0]);
if (argument_count > 5 && argument[5] != -1 && _TILE_ID != -1 && tile_exists(_TILE_ID))
{
    tile_hidden_update_1a(_TILE_ID, argument[5]);
}
return _TILE_ID;
