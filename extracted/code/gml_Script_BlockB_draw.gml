if (Chain_hang && Chain_connected)
{
    if (!surface_exists(ChainLink_surf))
    {
        ChainLink_surf = surface_create(ChainLink_W, ChainLink_H);
        surface_set_target(ChainLink_surf);
        draw_clear_alpha(c_black, 0);
        var _XL = -4;
        draw_background_part(ts_Man_made_1a_WRB, 40, 8, 8, 8, _XL, 0);
        draw_background_part(ts_Man_made_1a_WRB, 48, 8, 8, 8, _XL + 8, 0);
        surface_reset_target();
    }
    if (Chain_can_draw)
    {
        pal_swap_set(global.palette_image, Chain_PI);
        for (var _i = 0; _i < ChainLink_COUNT; _i++)
        {
            draw_surface(ChainLink_surf, Chain_XL, Chain_YT + (ChainLink_H * _i));
        }
        pal_swap_reset();
    }
}
GameObjectB_draw_2();
