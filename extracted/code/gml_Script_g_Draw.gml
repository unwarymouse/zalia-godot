g_create_sprites();
var _i = ds_list_size(StarSky_dl_surfaces) - 1;
while (_i >= 0)
{
    if (!surface_exists(ds_list_find_value(StarSky_dl_surfaces, _i)))
    {
        var _count1 = ds_grid_height(p.dg_color_seq);
        ds_list_set(StarSky_dl_surfaces, _i, surface_create(256, 256));
        surface_set_target(ds_list_find_value(StarSky_dl_surfaces, _i));
        draw_clear_alpha(c_black, 0);
        var _j = ds_grid_width(dg_StarSky_data) - 1;
        while (_j >= 0)
        {
            var _x = ds_grid_get(dg_StarSky_data, _j, 1);
            var _y = ds_grid_get(dg_StarSky_data, _j, 2);
            var _idx = ds_grid_get(dg_StarSky_data, _j, 0);
            _idx += _i;
            _idx = _idx % _count1;
            var _color = ds_grid_get(p.dg_color_seq, 1, _idx);
            draw_point_colour(_x, _y, _color);
            _j--;
        }
        surface_reset_target();
    }
    _i--;
}
if (!surface_exists(global.Rain1_srf))
{
    var _ts_XL = 0;
    var _ts_yt = 96;
    global.Rain1_srf = surface_create(global.Rain1_srf_W, global.Rain1_srf_H);
    surface_set_target(global.Rain1_srf);
    draw_clear_alpha(c_black, 0);
    var _count1 = global.Rain1_srf_W div global.Rain1_LOOP_SIZE;
    var _count2 = global.Rain1_srf_H div global.Rain1_LOOP_SIZE;
    for (_i = 0; _i < _count1; _i++)
    {
        for (var _j = 0; _j < _count2; _j++)
        {
            var _x0 = global.Rain1_LOOP_SIZE * _i;
            var _y0 = global.Rain1_LOOP_SIZE * _j;
            for (var _k = 0; _k < 4; _k++)
            {
                var _ts_xl = _ts_XL;
                var _xl = _x0;
                var _yt = _y0;
                if (_k == 1 || _k == 2)
                {
                    _ts_xl += global.Rain1_TILE_SIZE;
                }
                if (_k & 1)
                {
                    _xl += global.Rain1_TILE_SIZE;
                }
                if (_k > 1)
                {
                    _yt += global.Rain1_TILE_SIZE;
                }
                draw_background_part(global.Rain1_TS, _ts_xl, _ts_yt, global.Rain1_TILE_SIZE, global.Rain1_TILE_SIZE, _xl, _yt);
            }
        }
    }
    surface_reset_target();
}
if (global.Rain_is_active)
{
    pal_swap_set(global.palette_image, global.Rain_pi);
    draw_surface(global.Rain1_srf, global.Rain_xl, global.Rain_yt);
    pal_swap_reset();
}
