if (USE_SURF)
{
    for (var _i = 0; _i < Platform_COUNT; _i++)
    {
        if (!ds_grid_get(dg_platform, _i, SURF_IDX) || !surface_exists(ds_grid_get(dg_platform, _i, SURF_IDX)))
        {
            ds_grid_set(dg_platform, _i, SURF_IDX, surface_create(16, 16));
            surface_set_target(ds_grid_get(dg_platform, _i, SURF_IDX));
            draw_clear_alpha(c_black, 0);
            for (var _j = 0; _j < 4; _j++)
            {
                var _tsrc = ds_grid_get(dg_platform, _i, TSRC_IDX);
                _tsrc = _tsrc >> (_j << 3);
                var _ts;
                switch ((_tsrc >> 4) & 15)
                {
                    default:
                        _ts = 15;
                        break;
                    case 0:
                        _ts = 21;
                        break;
                    case 1:
                        _ts = 15;
                        break;
                    case 2:
                        _ts = 16;
                        break;
                    case 3:
                        _ts = 17;
                        break;
                }
                switch (_j)
                {
                    case 0:
                        _tsrc = 224;
                        break;
                    case 1:
                        _tsrc = 225;
                        break;
                    case 2:
                        _tsrc = 240;
                        break;
                    case 3:
                        _tsrc = 241;
                        break;
                }
                var _ts_x = ((_tsrc >> 0) & 15) << 3;
                var _ts_y = ((_tsrc >> 4) & 15) << 3;
                var _x = (_j & 1) << 3;
                var _y = (_j > 1) << 3;
                draw_background_part(_ts, _ts_x, _ts_y, 8, 8, _x, _y);
            }
            surface_reset_target();
        }
    }
}
else if (!ds_grid_get(dg_platform, 0, SPR_IDX))
{
    var _surf = surface_create(16, 16);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 0);
    for (var _i = 0; _i < Platform_COUNT; _i++)
    {
        for (var _j = 0; _j < 4; _j++)
        {
            var _tsrc = ds_grid_get(dg_platform, _i, TSRC_IDX) >> (_j << 3);
            _tsrc &= 255;
            var _ts;
            switch ((_tsrc >> 4) & 15)
            {
                default:
                    _ts = 15;
                    break;
                case 0:
                    _ts = 21;
                    break;
                case 1:
                    _ts = 15;
                    break;
                case 2:
                    _ts = 16;
                    break;
                case 3:
                    _ts = 17;
                    break;
            }
            switch (_j)
            {
                case 0:
                    _tsrc = 224;
                    break;
                case 1:
                    _tsrc = 225;
                    break;
                case 2:
                    _tsrc = 240;
                    break;
                case 3:
                    _tsrc = 241;
                    break;
            }
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            var _x = (_j & 1) << 3;
            var _y = (_j > 1) << 3;
            draw_background_part(_ts, _ts_x, _ts_y, 8, 8, _x, _y);
        }
        ds_grid_set(dg_platform, _i, SPR_IDX, sprite_create_from_surface(_surf, 0, 0, 16, 16, false, false, 0, 0));
    }
    surface_reset_target();
    surface_free(_surf);
}
