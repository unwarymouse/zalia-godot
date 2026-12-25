var _i = 0;
var _MAIN_OPTION = argument[_i++];
var _SUB_OPTION = -1;
if (argument_count > _i)
{
    _SUB_OPTION = argument[_i++];
}
if (argument[0] < 0 || argument[0] == RandoMAIN_ITEMS)
{
    if (ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2))
    {
        return 1;
    }
    if (argument[0] == RandoMAIN_ITEMS)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_SPELLS)
{
    for (_i = 0; _i < (RandoSPELL_COUNT - 1); _i++)
    {
        if (ds_grid_get(dg_RandoSPELL_Options, _i, 2) && _i != RandoSPELL_BACK)
        {
            return 1;
        }
    }
    if (argument[0] == RandoMAIN_SPELLS)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_DUNGEONS)
{
    for (_i = 0; _i < (RandoDUNGEON_COUNT - 1); _i++)
    {
        if (_i != RandoDUNGEON_LOCATION || ds_grid_get(dg_RandoITEM_Options, RandoITEM_LOCS, 2))
        {
            if (ds_grid_get(dg_RandoDUNGEON_Options, _i, 2) && _i != RandoDUNGEON_BACK)
            {
                return 1;
            }
        }
    }
    if (argument[0] == RandoMAIN_DUNGEONS)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_ENEMIES)
{
    for (_i = 0; _i < (RandoENEMY_COUNT - 1); _i++)
    {
        if (ds_grid_get(dg_RandoENEMY_Options, _i, 2) && _i != RandoENEMY_DIFF && _i != RandoENEMY_BACK)
        {
            return 1;
        }
    }
    if (argument[0] == RandoMAIN_ENEMIES)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_LVLCOST)
{
    if (ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_LVLCOST, 2))
    {
        return 1;
    }
    if (argument[0] == RandoMAIN_LVLCOST)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_XP)
{
    if (ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_XP, 2))
    {
        return 1;
    }
    if (argument[0] == RandoMAIN_XP)
    {
        return 0;
    }
}
if (argument[0] < 0 || argument[0] == RandoMAIN_OTHER)
{
    if (ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_PALETTE, 2))
    {
        return 1;
    }
    if (ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_DUNGEON_TS, 2))
    {
        return 1;
    }
    if (argument[0] == RandoMAIN_OTHER)
    {
        return 0;
    }
}
return 0;
