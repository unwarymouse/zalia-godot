if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
{
    tile_layer_delete(anarkhya_TILE_DEPTH1);
    tile_layer_delete(anarkhya_TILE_DEPTH2);
    for (var _i = 0; _i < DRAW_ROWS; _i++)
    {
        for (var _j = 0; _j < DRAW_CLMS; _j++)
        {
            var _x = _j << SHIFT;
            var _y = _i << SHIFT;
            var _ow_clm = (argument0 + _x) >> SHIFT;
            var _ow_row = (argument1 + _y) >> SHIFT;
            var _tile_data = ds_grid_get(dg_anarkhya_tsrc, _ow_clm, _ow_row);
            if (_tile_data != 0)
            {
                Overworld_tile_change_3(_tile_data, _x, _y, anarkhya_TILE_DEPTH1, 0);
            }
            _tile_data = ds_grid_get(dg_anarkhya_tsrc_detail, _ow_clm, _ow_row);
            if (_tile_data != 0)
            {
                Overworld_tile_change_3(_tile_data, _x, _y, anarkhya_TILE_DEPTH2, 0);
            }
        }
    }
}
else
{
    tile_layer_delete_(Tile_DEPTH1);
    for (var _i = 0; _i < DRAW_ROWS; _i++)
    {
        for (var _j = 0; _j < DRAW_CLMS; _j++)
        {
            var _x = _j << SHIFT;
            var _y = _i << SHIFT;
            var _ow_clm = (argument0 + _x) >> SHIFT;
            var _ow_row = (argument1 + _y) >> SHIFT;
            var _scale_x = 1;
            var _scale_y = 1;
            var _tile_data = ds_grid_get(dg_tsrc, _ow_clm, _ow_row);
            if (RandoTSRC_active)
            {
                var _val = ds_map_find_value(dm_Rando_TSRC, hex_str(_tile_data));
                if (!is_undefined(_val))
                {
                    _tile_data = (_val >> 2) << 2;
                }
            }
            var _tsrc0 = _tile_data & 255;
            if (g._YxY_)
            {
                if (_tsrc0 == 48 || _tsrc0 == 49 || _tsrc0 == 50 || _tsrc0 == 51 || _tsrc0 == 32 || _tsrc0 == 33 || _tsrc0 == 34 || _tsrc0 == 35 || _tsrc0 == 56 || _tsrc0 == 57 || _tsrc0 == 58 || _tsrc0 == 59 || _tsrc0 == 40)
                {
                    if (irandom(1))
                    {
                        _scale_x = -1;
                        _x += (1 << SHIFT);
                    }
                    if (irandom(1))
                    {
                        _scale_y = -1;
                        _y += (1 << SHIFT);
                    }
                }
            }
            var _ts = ds_list_find_value(g.dl_tileset, (_tile_data >> 8) & 255);
            var _tid = tile_change_2a(T_SIZE, _ts, _tsrc0, _x, _y, Tile_DEPTH1, 0);
            ds_grid_set(dg_tid, _j, _i, _tid);
            if (tile_exists(_tid))
            {
                tile_set_scale(_tid, _scale_x, _scale_y);
            }
        }
    }
}
