if (!g.dev_use_tile_markers)
{
    exit;
}
if (argument2 == -1 && argument3 == -1)
{
    exit;
}
for (var _i = 0; _i < 2; _i++)
{
    var _val;
    if (_i)
    {
        _val = argument3;
    }
    else
    {
        _val = argument2;
    }
    if (_val == -1)
    {
        continue;
    }
    var _depth;
    if (_i)
    {
        _depth = -2000;
    }
    else
    {
        _depth = -1000;
    }
    tile_delete_(tile_layer_find(_depth, argument0, argument1));
    if (_val)
    {
        tile_add_(g.ts_TILE_MARKER, ((_val >> 0) & 15) << 3, ((_val >> 4) & 15) << 3, 8, 8, argument0, argument1, _depth);
    }
}
