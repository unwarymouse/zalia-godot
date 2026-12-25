var _clm = (MapPaper_CLMS - paper_drawn_clms) << 1;
var _clms = MapTerrain_CLMS - _clm;
var _row = 0;
var _rows = MapTerrain_ROWS - _row;
var _grid_x2_base = ((global.OVERWORLD.pcrc_map >> 0) & 255) << 2;
_grid_x2_base += 2;
_grid_x2_base -= (MapTerrain_CLMS >> 1);
_grid_x2_base += _clm;
var _grid_y2_base = ((global.OVERWORLD.pcrc_map >> 8) & 255) << 2;
_grid_y2_base += 2;
_grid_y2_base -= (MapTerrain_ROWS >> 1);
_grid_y2_base += _row;
var _x_base = drawX + 8 + 8;
var _y_base = drawY + 8 + 8;
if (paper_drawn_clms && paper_drawn_clms < MapPaper_CLMS)
{
    _grid_x2_base--;
    _x_base -= 4;
    _clms++;
}
for (var _i = 0; _i < _rows; _i++)
{
    for (var _j = 0; _j < _clms; _j++)
    {
        var _grid_x2 = _grid_x2_base + _j;
        var _grid_y2 = _grid_y2_base + _i;
        var _tile_data = ds_grid_get(global.OVERWORLD.dg_tsrc, _grid_x2 >> 2, _grid_y2 >> 2);
        var _tsrc = _tile_data & 255;
        var _ts_x = ((_tsrc >> 0) & 15) << 4;
        var _ts_y = ((_tsrc >> 4) & 15) << 4;
        _ts_x += ((_grid_x2 & 3) << 2);
        _ts_y += ((_grid_y2 & 3) << 2);
        var _x = _x_base + (_j << 2);
        var _y = _y_base + (_i << 2);
        draw_background_part(ds_list_find_value(g.dl_tileset, (_tile_data >> 8) & 255), _ts_x, _ts_y, 4, 4, _x, _y);
    }
}
