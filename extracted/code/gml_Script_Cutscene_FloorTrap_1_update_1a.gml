var _count = CrumbleGround_CLMS * CrumbleGround_ROWS;
for (var _i = 0; _i < _count; _i++)
{
    var _clm = CrumbleGround_CLM + (_i % CrumbleGround_CLMS);
    var _row = CrumbleGround_ROW + (_i div CrumbleGround_CLMS);
    switch (argument0)
    {
        case 1:
            tile_change_1a(144, _clm << 3, _row << 3, 0);
            break;
        case 2:
            ds_grid_set(global.dg_solid, _clm, _row, 0);
            break;
    }
}
_count = MetalBlock_COUNT << 1;
for (var _i = 0; _i < _count; _i++)
{
    var _clm = MetalBlock_CLM + _i;
    var _row = MetalBlock_ROW;
    if (_clm >= g.rm_clms)
    {
        break;
    }
    switch (argument0)
    {
        case 1:
            tile_change_1a(160, _clm << 3, _row << 3, 0);
            tile_change_1a(160, _clm << 3, (_row + 1) << 3, 0);
            break;
        case 2:
            ds_grid_set(global.dg_solid, _clm, _row, 0);
            ds_grid_set(global.dg_solid, _clm, _row + 1, 0);
            break;
    }
}
