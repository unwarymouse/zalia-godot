var _OFF = T_SIZE - 1;
if ((dest_dist & _OFF) == _OFF)
{
    var _str = " ";
    var _tids = tile_get_ids_at_depth(Tile_DEPTH1);
    _str = "_tids length " + string(array_length_1d(_tids)) + ", ";
    _str += ("room total " + string(tile_get_count()) + ", ");
    show_debug_message(_str);
    _tids = 0;
}
