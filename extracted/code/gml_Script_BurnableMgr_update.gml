var _clm = 0;
var _row = 0;
can_draw = 0;
var _i = ds_list_size(g.go_mgr.dl_goc2) - 1;
while (_i >= 0)
{
    with (ds_list_find_value(g.go_mgr.dl_goc2, _i))
    {
        _clm = x >> 3;
        _row = y >> 3;
        if (state == state_NORMAL && type_bits & BIT_FIR1 && is_in_grid(_clm, _row, ds_grid_width(other.dg_RmTile_Burnable), ds_grid_height(other.dg_RmTile_Burnable)) && isVal(ds_grid_get(other.dg_RmTile_Burnable, _clm, _row) & 255, 1, 2))
        {
            if (BurnableMgr_update_1a(_clm, _row, 1))
            {
                state = 0;
            }
        }
    }
    _i--;
}
var _COUNT = ds_grid_width(dg_Burnable);
if (!_COUNT)
{
    exit;
}
if (!ds_grid_get(dg_Burnable, _COUNT - 1, 2))
{
    _i = _COUNT - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(dg_Burnable, _i, 2))
        {
            ds_grid_resize(dg_Burnable, _i + 1, ds_grid_height(dg_Burnable));
            _COUNT = ds_grid_width(dg_Burnable);
            break;
        }
        _i--;
    }
}
var _can_play_sound = 0;
_i = _COUNT - 1;
while (_i >= 0)
{
    if (!ds_grid_get(dg_Burnable, _i, 2))
    {
        ds_grid_set(dg_Burnable, _i, 3, 0);
        ds_grid_set(dg_Burnable, _i, 4, 0);
    }
    else
    {
        ds_grid_set_post(dg_Burnable, _i, 2, ds_grid_get(dg_Burnable, _i, 2) - 1);
        ds_grid_set(dg_Burnable, _i, 4, 1);
        can_draw = 1;
        _can_play_sound = _can_play_sound || ds_grid_get(dg_Burnable, _i, 2) >= SMALL_SPR_CUE;
        if (!ds_grid_get(dg_Burnable, _i, 2))
        {
            _clm = ds_grid_get(dg_Burnable, _i, 5) >> 3;
            _row = ds_grid_get(dg_Burnable, _i, 6) >> 3;
            var _val;
            if (ds_grid_get(dg_Burnable, _i, 0) == 1)
            {
                _val = 0;
            }
            else
            {
                _val = -1;
            }
            tile_change_1a(ds_grid_get(dg_Burnable, _i, 1), _clm << 3, _row << 3, 0, 0, _val);
            _clm--;
            _row--;
            for (var _j = 0; _j < 9; _j++)
            {
                if (_j == 4)
                {
                    continue;
                }
                var _clm1 = _clm + (_j % 3);
                var _row1 = _row + (_j div 3);
                if (is_in_grid(_clm1, _row1, ds_grid_width(dg_RmTile_Burnable), ds_grid_height(dg_RmTile_Burnable)) && byte(ds_grid_get(dg_RmTile_Burnable, _clm1, _row1)) == 3)
                {
                    tile_change_1a(ds_grid_get(dg_Burnable, _i, 1), _clm1 << 3, _row1 << 3, 0, 0);
                    ds_grid_set(dg_RmTile_Burnable, _clm1, _row1, 0);
                }
            }
        }
        if (ds_grid_get(dg_Burnable, _i, 3))
        {
            ds_grid_set_post(dg_Burnable, _i, 3, ds_grid_get(dg_Burnable, _i, 3) - 1);
        }
        if (!ds_grid_get(dg_Burnable, _i, 3))
        {
            _clm = (ds_grid_get(dg_Burnable, _i, 5) >> 3) - 1;
            _row = (ds_grid_get(dg_Burnable, _i, 6) >> 3) - 1;
            for (var _j = 0; _j < 9; _j++)
            {
                if (_j == 4)
                {
                    continue;
                }
                var _clm1 = _clm + (_j % 3);
                var _row1 = _row + (_j div 3);
                if (is_in_grid(_clm1, _row1, ds_grid_width(dg_RmTile_Burnable), ds_grid_height(dg_RmTile_Burnable)) && isVal(byte(ds_grid_get(dg_RmTile_Burnable, _clm1, _row1)), 1, 2))
                {
                    if (ds_grid_get(dg_Burnable, _i, 2) <= 16 || !irandom(1))
                    {
                        BurnableMgr_update_1a(_clm1, _row1);
                    }
                }
            }
        }
    }
    _i--;
}
