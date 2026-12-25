var _dl_hidden_COPY = ds_list_create();
ds_list_copy(_dl_hidden_COPY, g.dl_hidden_tiles);
var _COUNT = ds_list_size(_dl_hidden_COPY);
for (var _i = 0; _i < _COUNT; _i++)
{
    var _tile_id = ds_list_find_value(_dl_hidden_COPY, _i);
    if (tile_exists(_tile_id))
    {
        tile_hidden_update_1a(_tile_id, val(ds_map_find_value(g.dm_hidden_tiles, string(_tile_id))));
    }
    else
    {
        tile_hidden_update_1a(_tile_id, 0);
    }
}
ds_list_destroy(_dl_hidden_COPY);
_dl_hidden_COPY = undefined;
