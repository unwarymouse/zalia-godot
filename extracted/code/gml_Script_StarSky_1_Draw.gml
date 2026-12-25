var _TIME = g.counter1 >> 4;
if (CAM_LOCKED)
{
    for (var _i = 0; _i < ROWS; _i++)
    {
        for (var _j = 0; _j < CLMS; _j++)
        {
            var _idx = (_TIME + _i + _j) & 3;
            if (surface_exists(ds_list_find_value(g.StarSky_dl_surfaces, _idx)))
            {
                var _x = viewXL() + (SPR_W * _j);
                var _y = viewYT() + (SPR_H * _i);
                draw_surface(ds_list_find_value(g.StarSky_dl_surfaces, _idx), _x, _y);
            }
        }
    }
}
else
{
    var _i = (room_height >> 8) - 1;
    while (_i >= 0)
    {
        var _j = (room_width >> 8) - 1;
        while (_j >= 0)
        {
            var _idx = (_TIME + _i + _j) & 3;
            if (surface_exists(ds_list_find_value(g.StarSky_dl_surfaces, _idx)))
            {
                var _x = _j << 8;
                var _y = _i << 8;
                if (g.view_lock_rm & 12 || g.rm_rows == 1)
                {
                    _y = viewYT();
                }
                if (!rectInView(_x, _y, SPR_W, SPR_H))
                {
                }
                else
                {
                    draw_surface(ds_list_find_value(g.StarSky_dl_surfaces, _idx), _x, _y);
                }
            }
            _j--;
        }
        _i--;
    }
}
