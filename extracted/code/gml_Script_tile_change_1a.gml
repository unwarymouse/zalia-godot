if ((argument[1] >> 3) < 0 || (argument[1] >> 3) >= g.rm_clms || (argument[2] >> 3) < 0 || (argument[2] >> 3) >= g.rm_rows)
{
    return -1;
}
var _SOLID = -1;
if (argument_count > 5)
{
    _SOLID = argument[5];
}
var _unique = -1;
if (argument_count > 6)
{
    _unique = argument[6];
}
var _HIDDEN = -1;
if (argument_count > 7)
{
    _HIDDEN = argument[7];
}
if (_SOLID != -1)
{
    ds_grid_set(global.dg_solid, argument[1] >> 3, argument[2] >> 3, _SOLID);
}
if (_unique && !(_unique >> 8))
{
    var _IDX = ds_list_find_index(g.dl_TILE_DEPTHS, argument[0]);
    if (_IDX != -1)
    {
        _unique = (_IDX << 8) | (_unique & 255);
    }
}
if (_unique != -1 && _unique & 255)
{
    if (isVal(_unique & 255, 160, 163, 168, 171))
    {
        ds_grid_set(g.dg_RmTile_Break, argument[1] >> 3, argument[2] >> 3, _unique);
    }
    else if (isVal(_unique & 255, 172, 173))
    {
        ds_grid_set(g.dg_RmTile_Liquid, argument[1] >> 3, argument[2] >> 3, _unique);
    }
}
dev_update_tile_marker_layer(argument[1], argument[2], _SOLID, _unique);
var _tile_id = -1;
if (argument[3] != -1)
{
    _tile_id = tile_layer_find(argument[0], argument[1], argument[2]);
    tile_delete_(_tile_id);
    if (argument[3] && background_exists(argument[3]))
    {
        _tile_id = tile_add_(argument[3], ((argument[4] >> 0) & 15) << 3, ((argument[4] >> 4) & 15) << 3, 8, 8, argument[1], argument[2], argument[0]);
    }
}
if (_tile_id != -1 && _HIDDEN != -1)
{
    tile_hidden_update_1a(_tile_id, _HIDDEN);
}
return _tile_id;
