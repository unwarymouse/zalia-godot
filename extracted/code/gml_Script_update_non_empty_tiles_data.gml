var _DK1 = "_TSRC";
var _FILE_NAME0 = "TilesetData01.txt";
var _surf = 0;
var _dl_qual_tiles = ds_list_create();
var _dl_qual_ts = ds_list_create();
ds_list_add(_dl_qual_ts, 1, 2, 3, 4, 5);
ds_list_add(_dl_qual_ts, 7, 8, 9, 10, 11, 12, 13, 14, 36);
ds_list_add(_dl_qual_ts, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30);
ds_list_add(_dl_qual_ts, 31, 32, 38);
var _TS_COUNT = ds_list_size(_dl_qual_ts);
for (var _i = 0; _i < _TS_COUNT; _i++)
{
    var _ts = ds_list_find_value(_dl_qual_ts, _i);
    var _ts_name = background_get_name(_ts);
    var _ts_w = background_get_width(_ts);
    var _ts_h = background_get_height(_ts);
    var _tile_w = val(ds_map_find_value(g.dm_tileset, _ts_name + "_Tile" + "_Width"), 8);
    var _tile_h = val(ds_map_find_value(g.dm_tileset, _ts_name + "_Tile" + "_Height"), 8);
    _surf = surface_create(_ts_w, _ts_h);
    surface_set_target(_surf);
    draw_clear_alpha(c_black, 0);
    draw_background(_ts, 0, 0);
    for (var _j = 0; _j < _ts_h; _j++)
    {
        for (var _k = 0; _k < _ts_w; _k++)
        {
            var _color1 = draw_getpixel_ext(_k, _j);
            if ((_color1 >> 24) & 255)
            {
                var _tsrc = (_j << 4) | _k;
                ds_list_add(_dl_qual_tiles, _ts_name + _DK1 + hex_str(_tsrc, 4));
                _k = ((_k + _tile_w) div _tile_w) * _tile_w;
                if (_k >= _ts_w)
                {
                    _k = 0;
                    _j = ((_j + _tile_h) div _tile_h) * _tile_h;
                }
            }
        }
    }
    surface_reset_target();
    surface_free(_surf);
}
var _ENCODED = ds_list_write(_dl_qual_tiles);
var _FILE = file_text_open_write(working_directory + _FILE_NAME0);
file_text_write_string(_FILE, _ENCODED);
file_text_close(_FILE);
repeat (1)
{
    show_debug_message("");
}
show_debug_message("g_Draw(). Tile data saved to '" + _FILE_NAME0 + "'!");
repeat (1)
{
    show_debug_message("");
}
show_debug_message("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
show_debug_message("THIS IS A REMINDER TO MOVE(NOT COPY) FILE '" + _FILE_NAME0 + "' FROM THE %localappdata% DIRECTORY TO ITS Included Files DIRECTORY!");
show_debug_message("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
repeat (1)
{
    show_debug_message("");
}
if (surface_exists(_surf))
{
    surface_free(_surf);
}
ds_list_destroy(_dl_qual_ts);
_dl_qual_ts = undefined;
ds_list_destroy(_dl_qual_tiles);
_dl_qual_tiles = undefined;
