var _X = argument0;
var _Y = argument1;
var _Blocks_CLMS = argument2;
var _Blocks_ROWS = argument3;
var _Blocks_COUNT = argument4;
for (var _i = 0; _i < _Blocks_COUNT; _i++)
{
    var _x0 = _X + (((_i % _Blocks_CLMS) * BlockTile_CLMS) << 3);
    var _y0 = _Y + (((_i div _Blocks_CLMS) * BlockTile_ROWS) << 3);
    for (var _j = 0; _j < BlockTile_COUNT; _j++)
    {
        var _x = _x0 + ((_j % BlockTile_CLMS) << 3);
        var _y = _y0 + ((_j div BlockTile_CLMS) << 3);
        var _tsrc = ds_grid_get(dg_Block_Crumble_TSRC, _j div BlockTile_CLMS, _j % BlockTile_CLMS);
        draw_background_part(Block_Crumble_TS, ((_tsrc >> 0) & 15) << 3, ((_tsrc >> 4) & 15) << 3, 8, 8, _x, _y);
    }
}
