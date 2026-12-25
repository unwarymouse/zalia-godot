var _dg_Options = ds_grid_create(0, 0);
var _COUNT;
switch (argument[0])
{
    default:
        ds_grid_destroy(_dg_Options);
        _dg_Options = undefined;
        exit;
        break;
    case RandoState_MAIN:
        RandoMAIN_cursor = 0;
        _COUNT = RandoMAIN_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoMAIN_Options);
        break;
    case RandoState_ITEM:
        RandoITEM_cursor = 0;
        _COUNT = RandoITEM_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoITEM_Options);
        break;
    case RandoState_SPELL:
        RandoSPELL_cursor = 0;
        _COUNT = RandoSPELL_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoSPELL_Options);
        break;
    case RandoState_DUNGEON:
        RandoDUNGEON_cursor = 0;
        _COUNT = RandoDUNGEON_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoDUNGEON_Options);
        break;
    case RandoState_ENEMY:
        RandoENEMY_cursor = 0;
        _COUNT = RandoENEMY_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoENEMY_Options);
        break;
    case RandoState_OTHER:
        RandoOTHER_MAIN_cursor = 0;
        _COUNT = RandoOTHER_MAIN_cursor_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoOTHER_Options);
        break;
    case RandoState_SEED:
        RandoSEED_cursor = 0;
        _COUNT = RandoSEED_COUNT;
        ds_grid_copy(_dg_Options, dg_RandoSEED_Options);
        break;
}
if (argument[0] == RandoState_ITEM)
{
    if (!ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2))
    {
        RandoITEM_cursor = RandoITEM_LOCS;
    }
    else
    {
        RandoITEM_cursor = 0;
    }
}
else
{
    for (var _i = 0; _i < (_COUNT - 1); _i++)
    {
        if (ds_grid_get(_dg_Options, _i, 2) >= 0)
        {
            switch (argument[0])
            {
                case RandoState_MAIN:
                    RandoMAIN_cursor = _i;
                    break;
                case RandoState_SPELL:
                    RandoSPELL_cursor = _i;
                    break;
                case RandoState_DUNGEON:
                    if (_i != RandoDUNGEON_LOCATION || ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2))
                    {
                        RandoDUNGEON_cursor = _i;
                        break;
                    }
                case RandoState_ENEMY:
                    RandoENEMY_cursor = _i;
                    break;
                case RandoState_OTHER:
                    RandoOTHER_MAIN_cursor = _i;
                    break;
                case RandoState_SEED:
                    RandoSEED_cursor = _i;
                    break;
            }
            break;
        }
    }
}
ds_grid_destroy(_dg_Options);
_dg_Options = undefined;
