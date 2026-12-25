var _ar_TILE_IDS = tile_get_ids();
var _i = array_length_1d(_ar_TILE_IDS) - 1;
while (_i >= 0)
{
    tile_delete_(_ar_TILE_IDS[_i]);
    _i--;
}
_ar_TILE_IDS = 0;
