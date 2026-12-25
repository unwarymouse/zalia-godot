for (var _i = 0; _i < 4; _i++)
{
    var _x = spawn_xl + ((_i & 1) << 3);
    var _y = spawn_yt + ((_i > 1) << 3);
    tile_change_1a(DEPTH_BG, _x, _y, 0, 0, 0, 0, 0);
}
