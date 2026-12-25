with (global.OVERWORLD)
{
    switch (argument0)
    {
        case TileChangeEvent_TYPE_BOOT1:
            var _i = ds_grid_width(dg_ChangeTiles_Boots) - 1;
            while (_i >= 0)
            {
                var _clm = (ds_grid_get(dg_ChangeTiles_Boots, _i, 0) >> 0) & 255;
                var _row = (ds_grid_get(dg_ChangeTiles_Boots, _i, 0) >> 8) & 255;
                ds_grid_set(dg_solid, _clm, _row, ds_grid_get(dg_ChangeTiles_Boots, _i, 1));
                ds_grid_set(dg_tsrc, _clm, _row, ds_grid_get(dg_ChangeTiles_Boots, _i, 2));
                _i--;
            }
            break;
    }
}
