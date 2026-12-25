if (!can_draw_self)
{
    exit;
}
switch (ver)
{
    case 1:
        draw_sprite_(sprite, 0, drawX, drawY, palidx);
        break;
    case 2:
        pal_swap_set(global.palette_image, palidx_base);
        for (var _i = 0; _i < Tile_COUNT; _i++)
        {
            var _x = xl + (_i << 3);
            draw_background_part(Raft_TS, Raft_TS_X, Raft_TS_Y, 8, 8, _x, yt);
        }
        pal_swap_reset();
        break;
}
GO_draw_body_hb();
