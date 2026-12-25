switch (ver)
{
    case 1:
        var _DEBUG = 0 && !(g.counter1 & 63);
        var _COPY_COUNT = COPY_COUNT + 1;
        var _copy_count = _COPY_COUNT;
        var _PAGES_Y = g.rm_pages_y;
        pal_swap_set(global.palette_image, palidx);
        for (var _i = 0; _i < _PAGES_Y; _i++)
        {
            for (var _j = 0; _j < CLOUD_COUNT; _j++)
            {
                _copy_count = _COPY_COUNT + (_i & 1);
                for (var _k = 0; _k < _copy_count; _k++)
                {
                    var _x = ds_grid_get(dg_cloud, _j, 0) + (_k * DIST1);
                    var _y = ds_grid_get(dg_cloud, _j, 1) + (_i << 8);
                    _x -= DIST1;
                    if (_i & 1)
                    {
                        _x -= (DIST1 >> 1);
                    }
                    if (_DEBUG)
                    {
                        db_Cloud1_1a(_j, _x, _y);
                    }
                    if (rectInView(_x, _y, ds_grid_get(dg_cloud, _j, 5), ds_grid_get(dg_cloud, _j, 6)))
                    {
                        _x += (ds_grid_get(dg_cloud, _j, 5) >> 1);
                        _x += DRAW_XOFF;
                        _y += (ds_grid_get(dg_cloud, _j, 6) >> 1);
                        _y += DRAW_YOFF;
                        draw_sprite_(ds_grid_get(dg_cloud, _j, 4), 0, _x, _y);
                    }
                    else if (_x > viewXC())
                    {
                        break;
                    }
                }
            }
        }
        pal_swap_reset();
        if (_DEBUG)
        {
            sdm("");
            sdm("");
            sdm("");
            sdm("");
        }
        break;
    case 2:
        var _DEBUG = 0 && !(g.counter1 & 63);
        var _COPY_COUNT = COPY_COUNT + 1;
        var _copy_count = _COPY_COUNT;
        var _CloudArea_yt = CloudArea_YT;
        var _DIST1 = CloudArea_H + DIST3;
        var _COUNT1 = CloudArea_YB div _DIST1;
        _COUNT1++;
        var _YOFF = -(CloudArea_YT & 255);
        pal_swap_set(global.palette_image, palidx);
        for (var _i = 0; _i < _COUNT1; _i++)
        {
            var _y_base = CloudArea_YT - (_i * _DIST1);
            for (var _j = 0; _j < CLOUD_COUNT; _j++)
            {
                var _y = _y_base + (ds_grid_get(dg_cloud, _j, 1) + _YOFF);
                _copy_count = _COPY_COUNT + (_i & 1);
                for (var _k = 0; _k < _copy_count; _k++)
                {
                    var _x = ds_grid_get(dg_cloud, _j, 0) + (_k * DIST1);
                    _x -= DIST1;
                    if (_i & 1)
                    {
                        _x -= (DIST1 >> 1);
                    }
                    if (_DEBUG)
                    {
                        db_Cloud1_1a(_j, _x, _y);
                    }
                    if (rectInView(_x, _y, ds_grid_get(dg_cloud, _j, 5), ds_grid_get(dg_cloud, _j, 6)))
                    {
                        _x += (ds_grid_get(dg_cloud, _j, 5) >> 1);
                        _y += (ds_grid_get(dg_cloud, _j, 6) >> 1);
                        _y += DRAW_YOFF;
                        draw_sprite_(ds_grid_get(dg_cloud, _j, 4), 0, _x, _y);
                    }
                    else if (_x > viewXC())
                    {
                        break;
                    }
                }
            }
        }
        pal_swap_reset();
        if (_DEBUG)
        {
            sdm("");
            sdm("");
            sdm("");
            sdm("");
        }
        break;
}
