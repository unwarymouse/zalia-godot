if (argument0 < 0)
{
    exit;
}
var _TILE_ID = argument0;
var _HIDE_NEW = argument1;
var _DATAKEY = string(_TILE_ID);
var _IDX = ds_list_find_index(g.dl_hidden_tiles, _TILE_ID);
if (!tile_exists(_TILE_ID) || _HIDE_NEW == 0)
{
    if (!is_undefined(ds_map_find_value(g.dm_hidden_tiles, _DATAKEY)))
    {
        ds_map_delete(g.dm_hidden_tiles, _DATAKEY);
    }
    if (_IDX != -1)
    {
        ds_list_delete(g.dl_hidden_tiles, _IDX);
    }
    if (tile_exists(_TILE_ID))
    {
        tile_set_visible(_TILE_ID, 1);
    }
}
else if (_HIDE_NEW)
{
    ds_map_set(g.dm_hidden_tiles, _DATAKEY, _HIDE_NEW);
    if (_IDX == -1)
    {
        ds_list_add(g.dl_hidden_tiles, _TILE_ID);
    }
    tile_hidden_update_1b(_TILE_ID, _HIDE_NEW);
}
