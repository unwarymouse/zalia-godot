var _TILESET, _SOLID;
if (argument0)
{
    _SOLID = 1;
    _TILESET = 15;
}
else
{
    _SOLID = 0;
    _TILESET = 0;
}
for (var _i = 0; _i < Blocks_COUNT_Y; _i++)
{
    for (var _j = 0; _j < Blocks_COUNT_X; _j++)
    {
        for (var _k = 0; _k < 4; _k++)
        {
            var _x = xl + (_j << 4) + ((_k & 1) << 3);
            var _y = yt + (_i << 4) + ((_k > 1) << 3);
            var _tsrc = str_hex(string_copy(Blocks_TSRC, (_k << 1) + 1, 2));
            tile_change_1a(Blocks_DEPTH, _x, _y, _TILESET, _tsrc, _SOLID);
        }
    }
}
aud_play_sound(Blocks_SND_CHANGE);
