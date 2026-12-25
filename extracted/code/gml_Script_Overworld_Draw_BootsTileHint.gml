switch (BootsTileIndicator_VER)
{
    case 1:
        var _PC_X = ow_pc_xy(0);
        var _PC_Y = ow_pc_xy(1);
        var _pc_clm = (pcrc >> 0) & 255;
        var _pc_row = (pcrc >> 8) & 255;
        if (WaterSparkle_timer >= WaterSparkle_CUE1)
        {
            var _i = ds_grid_width(dg_WaterSparkle) - 1;
            while (_i >= 1)
            {
                var _owrc = ds_grid_get(dg_WaterSparkle, _i, 0);
                if (_owrc >= 0)
                {
                    for (var _j = 1; _j <= 4; _j++)
                    {
                        var _val = WaterSparkle_CUE1;
                        _val += ((WaterSparkle_DURATION1 - WaterSparkle_DURATION2) * (_j - 1));
                        if (WaterSparkle_timer >= _val && WaterSparkle_timer < (_val + WaterSparkle_DURATION1))
                        {
                            _ow_clm = (_owrc >> 0) & 255;
                            _ow_row = (_owrc >> 8) & 255;
                            var _x = _ow_clm << 4;
                            var _y = _ow_row << 4;
                            _x += ((ds_grid_get(dg_WaterSparkle, _i, _j) >> 0) & 15);
                            _y += ((ds_grid_get(dg_WaterSparkle, _i, _j) >> 4) & 15);
                            _x = _PC_X + (_x - pc_ow_x);
                            _y = _PC_Y + (_y - pc_ow_y);
                            _x += -move_x;
                            _y += -move_y;
                            if (WaterSparkle_timer < (_val + (WaterSparkle_DURATION1 >> 1)))
                            {
                                _x++;
                                _y--;
                            }
                            draw_point_colour(_x, _y, p.C_WHT1);
                        }
                    }
                }
                _i--;
            }
        }
        break;
    case 2:
        var _PC_X = ow_pc_xy(0);
        var _PC_Y = ow_pc_xy(1);
        var _i = ds_list_size(dl_WaterSparkle_idx) - 1;
        while (_i >= 0)
        {
            var _idx = ds_list_find_value(dl_WaterSparkle_idx, _i);
            var _owrc = ds_grid_get(dg_BTI, _idx, 0);
            _ow_clm = (_owrc >> 0) & 255;
            _ow_row = (_owrc >> 8) & 255;
            var _x1 = _ow_clm << 4;
            var _y1 = _ow_row << 4;
            _x1 = _PC_X + (_x1 - pc_ow_x);
            _y1 = _PC_Y + (_y1 - pc_ow_y);
            _x1 += -move_x;
            _y1 += -move_y;
            if (rectInRect(_x1, _y1, T_SIZE, T_SIZE, viewXL(), viewYT(), viewW(), viewH()))
            {
                for (var _j = 0; _j < 3; _j++)
                {
                    var _idx1 = 2 + (_j << 1);
                    var _val1 = ds_grid_get(dg_BTI, _idx, _idx1);
                    if (_val1)
                    {
                        var _val2 = ds_grid_get(dg_BTI, _idx, _idx1 + 1);
                        for (var _k = 0; _k < 4; _k++)
                        {
                            if ((_j == 0 && isVal(_k, 1, 2)) || (_j == 1 && _k != 1) || (_j == 2 && _k != 2))
                            {
                                continue;
                            }
                            var _val = _val2 >> (_k << 3);
                            _val &= 255;
                            var _x = _x1 + ((_val >> 0) & 15);
                            var _y = _y1 + ((_val >> 4) & 15);
                            if (_val1 == 2)
                            {
                                _x++;
                                _y--;
                            }
                            draw_point_colour(_x, _y, p.C_WHT1);
                        }
                    }
                }
            }
            _i--;
        }
        break;
}
