if (!argument0 || argument0 >= room_width || !argument1 || argument1 >= room_height)
{
    return 0;
}
var _CLM = argument0 >> 3;
var _ROW = argument1 >> 3;
if (!ds_grid_get(global.dg_solid, _CLM, _ROW))
{
    return ds_grid_get(global.dg_solid, _CLM, _ROW);
}
if (!(argument0 & 7) || !(argument1 & 7))
{
    if (!(argument0 & 7) && !(argument1 & 7))
    {
        if (!ds_grid_get(global.dg_solid, _CLM - 1, _ROW - 1) || !ds_grid_get(global.dg_solid, _CLM, _ROW - 1) || !ds_grid_get(global.dg_solid, _CLM - 1, _ROW + 1))
        {
            return 0;
        }
    }
    else if (!(argument0 & 7) && !ds_grid_get(global.dg_solid, _CLM - 1, _ROW + 1))
    {
        return 0;
    }
    else if (!(argument1 & 7) && !ds_grid_get(global.dg_solid, _CLM, _ROW - 1))
    {
        return 0;
    }
}
return ds_grid_get(global.dg_solid, _CLM, _ROW);
