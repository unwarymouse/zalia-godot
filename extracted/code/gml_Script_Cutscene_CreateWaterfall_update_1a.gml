var _X = argument0;
var _Y = argument1;
var _Tile_CLMS = argument2;
var _BlocksTile_COUNT = argument3;
for (var _i = 0; _i < _BlocksTile_COUNT; _i++)
{
    var _x = _X + ((_i % _Tile_CLMS) << 3);
    var _y = _Y + ((_i div _Tile_CLMS) << 3);
    tile_change_1a(Block_DEPTH, _x, _y, 0, 0, 0);
}
