if (!can_draw_self)
{
    exit;
}
if (Trigger_type == 2 && !is_undefined(Trigger_dg_tsrc))
{
    if (!surface_exists(Trigger_surf))
    {
        var _CLMS = ds_grid_width(Trigger_dg_tsrc);
        var _ROWS = ds_grid_height(Trigger_dg_tsrc);
        if (Trigger_surf == -1)
        {
            for (var _i = 0; _i < _CLMS; _i++)
            {
                for (var _j = 0; _j < _ROWS; _j++)
                {
                    var _x = Trigger_xl + (_i << 3);
                    var _y = Trigger_yt + (_j << 3);
                    if (_x >= 0 && _x < g.rm_w && _y >= 0 && _y < g.rm_h)
                    {
                        tile_layer_delete_at(Trigger_depth, _x, _y);
                    }
                }
            }
        }
        Trigger_surf = surface_create(_CLMS << 3, _ROWS << 3);
        surface_set_target(Trigger_surf);
        draw_clear_alpha(c_black, 0);
        for (var _i = 0; _i < _CLMS; _i++)
        {
            for (var _j = 0; _j < _ROWS; _j++)
            {
                var _ts = ds_list_find_value(g.dl_tileset, (ds_grid_get(Trigger_dg_tsrc, _i, _j) >> 8) & 255);
                var _tsrc = (ds_grid_get(Trigger_dg_tsrc, _i, _j) >> 0) & 255;
                draw_background_part(_ts, ((_tsrc >> 0) & 15) << 3, ((_tsrc >> 4) & 15) << 3, 8, 8, _i << 3, _j << 3);
            }
        }
        surface_reset_target();
    }
    pal_swap_set(global.palette_image, ds_grid_get(p.dg_depth_pi, Trigger_dg_depth_pi_idx, 1));
    draw_surface(Trigger_surf, Trigger_xl, Trigger_yt + Trigger_draw_yoff);
    pal_swap_reset();
}
if (ver == 2)
{
    if (!is_undefined(Wall_dg_tsrc))
    {
        if (!surface_exists(Wall_surf))
        {
            var _CLMS = ds_grid_width(Wall_dg_tsrc);
            var _ROWS = ds_grid_height(Wall_dg_tsrc);
            if (Wall_surf == -1)
            {
                for (var _i = 0; _i < _CLMS; _i++)
                {
                    for (var _j = 0; _j < _ROWS; _j++)
                    {
                        var _x = spawn_xl + (_i << 3);
                        var _y = spawn_yt + (_j << 3);
                        if (_x >= 0 && _x < g.rm_w && _y >= 0 && _y < g.rm_h)
                        {
                            tile_layer_delete_at(FGWALL_depth, _x, _y);
                        }
                    }
                }
            }
            Wall_surf = surface_create(_CLMS << 3, _ROWS << 3);
            surface_set_target(Wall_surf);
            draw_clear_alpha(c_black, 0);
            for (var _i = 0; _i < _CLMS; _i++)
            {
                for (var _j = 0; _j < _ROWS; _j++)
                {
                    var _ts = ds_list_find_value(g.dl_tileset, (ds_grid_get(Wall_dg_tsrc, _i, _j) >> 8) & 255);
                    var _tsrc = (ds_grid_get(Wall_dg_tsrc, _i, _j) >> 0) & 255;
                    draw_background_part(_ts, ((_tsrc >> 0) & 15) << 3, ((_tsrc >> 4) & 15) << 3, 8, 8, _i << 3, _j << 3);
                }
            }
            surface_reset_target();
        }
        pal_swap_set(global.palette_image, palidx);
        draw_surface(Wall_surf, drawX - ww_, drawY - hh_);
        pal_swap_reset();
    }
}
else
{
    GO_draw_sprite(sprite, palidx);
}
