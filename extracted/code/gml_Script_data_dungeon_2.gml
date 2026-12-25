data_dungeon_2a(argument0, -1);
var _OFF_X = 0;
if (map_clm_lft < 0)
{
    _OFF_X = -map_clm_lft;
}
var _OFF_Y = 0;
if (map_row_top < 0)
{
    _OFF_Y = -map_row_top;
}
if (_OFF_X || _OFF_Y)
{
    with (g.PAUSE_MENU)
    {
        var _i = ds_grid_width(dg_dngn_map) - 1;
        while (_i >= 0)
        {
            ds_grid_set(dg_dngn_map, _i, 0, ds_grid_get(dg_dngn_map, _i, 0) + _OFF_X);
            ds_grid_set(dg_dngn_map, _i, 1, ds_grid_get(dg_dngn_map, _i, 1) + _OFF_Y);
            _i--;
        }
    }
}
