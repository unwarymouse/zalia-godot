var _HBW = 4;
var _HBH = 4;
var _x = CLM_BASE << 3;
var _X_INC = CLM_OFF << 3;
var _Y = (global.pc.yt >> 3) << 3;
_Y = get_ground_y(global.pc.x, _Y, 1, _Y + sprite_get_height(spr_Placement_16x32));
_Y += -sprite_get_height(spr_Placement_16x32);
_Y += 8;
for (var _i = 0; _i < OPTION_CNT; _i++)
{
    ds_grid_set(dg_hb, _i, 0, _x + 2);
    ds_grid_set(dg_hb, _i, 1, _Y);
    ds_grid_set(dg_hb, _i, 2, _HBW);
    ds_grid_set(dg_hb, _i, 3, _HBH);
    if (inRange(_i, 0, 7) || inRange(_i, 10, 17))
    {
        _i++;
        ds_grid_set(dg_hb, _i, 0, ds_grid_get(dg_hb, _i - 1, 0));
        ds_grid_set(dg_hb, _i, 1, ds_grid_get(dg_hb, _i - 1, 1) + 16);
        ds_grid_set(dg_hb, _i, 2, ds_grid_get(dg_hb, _i - 1, 2));
        ds_grid_set(dg_hb, _i, 3, ds_grid_get(dg_hb, _i - 1, 3));
    }
    else if (inRange(_i, 23, 25))
    {
        ds_grid_set(dg_hb, _i, 0, ds_grid_get(dg_hb, _i - 3, 0));
        ds_grid_set(dg_hb, _i, 1, ds_grid_get(dg_hb, _i - 3, 1) + 16);
        ds_grid_set(dg_hb, _i, 2, ds_grid_get(dg_hb, _i - 3, 2));
        ds_grid_set(dg_hb, _i, 3, ds_grid_get(dg_hb, _i - 3, 3));
    }
    else if (inRange(_i, 26, 30))
    {
        ds_grid_set(dg_hb, _i, 0, ds_grid_get(dg_hb, _i, 0) - 96);
        ds_grid_set(dg_hb, _i, 1, _Y + ((_i & 1) << 4));
        ds_grid_set(dg_hb, _i, 2, _HBW);
        ds_grid_set(dg_hb, _i, 3, _HBH);
        if (!(_i & 1))
        {
            _x -= _X_INC;
        }
    }
    else
    {
    }
    _x += _X_INC;
}
