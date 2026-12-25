var _COUNT1 = ds_grid_width(dg_cling);
ds_grid_set(dg_cling, 0, 4, 0);
for (var _i = 1; _i < _COUNT1; _i++)
{
    var _a1 = _i < (_COUNT1 - 4);
    var _ib = (_i - 1) & 3;
    ds_grid_set(dg_cling, _i, 3, ds_grid_get(dg_cling, _i, 0));
    ds_grid_set(dg_cling, _i, 4, ds_grid_get(dg_cling, _i, 1));
    ds_grid_set(dg_cling, _i, 5, ds_grid_get(dg_cling, _i, 2));
    var _x = x;
    var _y = y;
    if (_a1)
    {
        _x = x + ((POINT_OFF + !(_ib & 1)) * sign_(_ib & 1));
        _y = y + ((POINT_OFF + !(_ib > 1)) * sign_(_ib > 1));
    }
    else if (_ib > 1)
    {
        _y = y + ((POINT_OFF + (_ib & 1)) * sign_(!(_ib & 1)));
    }
    else
    {
        _x = x + ((POINT_OFF + (_ib & 1)) * sign_(!(_ib & 1)));
    }
    ds_grid_set(dg_cling, _i, 1, _x);
    ds_grid_set(dg_cling, _i, 2, _y);
    ds_grid_set(dg_cling, _i, 0, collide_solid_grid(_x, _y) & 1);
    if (!ds_grid_get(dg_cling, _i, 0))
    {
        if (_x >= 0 && _y >= 0 && _x < g.rm_w && _y < g.rm_h && ds_grid_get(global.dg_chain, _x >> 3, _y >> 3))
        {
            ds_grid_set(dg_cling, _i, 0, 1);
        }
    }
    if (!ds_grid_get(dg_cling, _i, 0) && !pointInRect(_x, _y, cam_xl_min(), cam_yt_min(), cam_x_range(), cam_y_range()))
    {
        ds_grid_set(dg_cling, _i, 0, 1);
    }
    ds_grid_set(dg_cling, 0, 4, ds_grid_get(dg_cling, 0, 4) | ds_grid_get(dg_cling, _i, 0));
}
