if (g.menu_state)
{
    var _i = ds_grid_width(dg_terrain_surf) - 1;
    while (_i >= 0)
    {
        if (!surface_exists(ds_grid_get(dg_terrain_surf, _i, 0)))
        {
            var _dg_tile_data = ds_grid_create(0, 0);
            ds_grid_set(dg_terrain_surf, _i, 0, surface_create(TerrainSurf_W, TerrainSurf_H));
            surface_set_target(ds_grid_get(dg_terrain_surf, _i, 0));
            draw_clear_alpha(c_black, 0);
            ds_grid_read(_dg_tile_data, ds_grid_get(dg_terrain_surf, _i, 7));
            var _TILE_COUNT = ds_grid_width(_dg_tile_data);
            for (var _j = 0; _j < _TILE_COUNT; _j++)
            {
                var _xl = ds_grid_get(_dg_tile_data, _j, 0);
                var _yt = ds_grid_get(_dg_tile_data, _j, 1);
                var _ts = ds_grid_get(_dg_tile_data, _j, 2);
                var _ts_xl = ds_grid_get(_dg_tile_data, _j, 3);
                var _ts_yt = ds_grid_get(_dg_tile_data, _j, 4);
                draw_background_part(_ts, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
                _ts = ds_grid_get(_dg_tile_data, _j, 5);
                if (_ts)
                {
                    _ts_xl = ds_grid_get(_dg_tile_data, _j, 6);
                    _ts_yt = ds_grid_get(_dg_tile_data, _j, 7);
                    draw_background_part(_ts, _ts_xl, _ts_yt, 8, 8, _xl, _yt);
                }
            }
            surface_reset_target();
            ds_grid_destroy(_dg_tile_data);
            _dg_tile_data = undefined;
        }
        _i--;
    }
    if (!surface_exists(MapTears_srf))
    {
        MapTears_srf = surface_create(MapArea_W, MapArea_H);
        surface_set_target(MapTears_srf);
        draw_clear_alpha(c_black, 0);
        var _COLOR = global.C_ALPHA0;
        var _COUNT1 = ds_grid_width(dg_map_edge);
        var _COUNT2 = ds_grid_height(dg_map_edge);
        for (_i = 0; _i < _COUNT1; _i++)
        {
            for (var _j = 0; _j < _COUNT2; _j++)
            {
                var _val = ds_grid_get(dg_map_edge, _i, _j);
                if (_val != -1)
                {
                    _x_scale = sign_(_val == 254 || !(_val & 64));
                    _y_scale = sign_(_val == 254 || !(_val & 128));
                    var _xl = _i << 3;
                    var _yt = _j << 3;
                    _xl += (!_x_scale << 3);
                    _yt += (!_y_scale << 3);
                    var _ts_xl = ((_val >> 0) & 15) << 3;
                    var _ts_yt = ((_val >> 4) & 15) << 3;
                    _ts_yt *= (_val == 254);
                    draw_background_part_ext(g.TS_MENU, _ts_xl, _ts_yt, 8, 8, _xl, _yt, _x_scale, _y_scale, _COLOR, 1);
                }
            }
        }
        surface_reset_target();
    }
}
if (!Window_extra_draw_clms)
{
    exit;
}
if (!paper_drawn_clms)
{
    exit;
}
var _XL0 = 0;
var _YT0 = 0;
surface_set_target(MenuMap_srf);
draw_clear_alpha(c_black, 0);
draw_sprite_(525, 0, MapPaper_xl, MapPaper_yt, -1, MapPaper_w, MapPaper_h, COLOR_PAPER);
if (!g.dungeon_num)
{
    PauseMenu_Draw_map_Overworld8x8();
}
else if (paper_drawn_clms > 2)
{
    PauseMenu_draw_map_dungeon();
}
if (paper_drawn_clms)
{
    draw_surface_part(MapTears_srf, MapTearsSurf_xl, MapTearsSurf_yt, MapPaper_w, MapPaper_h, MapTearsDraw_xl, MapTearsDraw_yt);
}
surface_reset_target();
pal_swap_set(global.palette_image, PI_MENU1);
draw_surface(MenuMap_srf, MapArea_xl, MapArea_yt);
pal_swap_reset();
if (MenuMapPC_can_draw)
{
    if (g.dungeon_num)
    {
        draw_sprite_(MenuMapPC_DUNGEON_SPRITE, 0, MenuMapPC_x, MenuMapPC_y, global.PI_PC1, global.pc.xScale);
    }
    else if (MenuMapPC_use_sprite_sheet)
    {
        draw_sprite_part_(MenuMapPC_OW_sprite, 0, MenuMapPC_sheet_x, MenuMapPC_sheet_y, MenuMapPC_sprite_w, MenuMapPC_sprite_h, MenuMapPC_x, MenuMapPC_y, global.PI_PC1);
    }
    else
    {
        draw_sprite_(MenuMapPC_OW_sprite, MenuMapPC_OW_sprite_image_idx, MenuMapPC_x, MenuMapPC_y, global.PI_PC1);
    }
}
