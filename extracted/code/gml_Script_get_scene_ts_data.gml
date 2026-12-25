var _encoded = -1;
var _dl_ts_data = ds_map_find_value(g.dm_tile_file, "tilesets");
if (!is_undefined(_dl_ts_data))
{
    var _dl_ts_data_SIZE = ds_list_size(_dl_ts_data);
    if (_dl_ts_data_SIZE)
    {
        var _dm_ts_data = 0;
        var _dm_ts_info = ds_map_create();
        for (var _i = 0; _i < _dl_ts_data_SIZE; _i++)
        {
            var _ts_name = "";
            _dm_ts_data = ds_list_find_value(_dl_ts_data, _i);
            var _ts_data = ds_map_find_value(_dm_ts_data, "source");
            if (!is_undefined(_ts_data) && !string_pos("palette", _ts_data))
            {
                var _j = string_length(_ts_data);
                while (_j >= 1)
                {
                    var _char = string_char_at(_ts_data, _j);
                    if (_char == ".")
                    {
                        _ts_name = "";
                    }
                    else
                    {
                        if (_char == "/")
                        {
                            var _ts_asset_idx = val(ds_map_find_value(g.dm_tileset, _ts_name), 32);
                            var _num = val(ds_map_find_value(_dm_ts_info, "_Count")) + 1;
                            ds_map_set(_dm_ts_info, "_Count", _num);
                            ds_map_set(_dm_ts_info, hex_str(_num) + "_Datakey", hex_str(_i));
                            ds_map_set(_dm_ts_info, hex_str(_i) + "_name", _ts_name);
                            ds_map_set(_dm_ts_info, hex_str(_i) + "_idx", _ts_asset_idx);
                            ds_map_set(_dm_ts_info, hex_str(_i) + "firstgid", val(ds_map_find_value(_dm_ts_data, "firstgid")));
                            ds_map_set(_dm_ts_info, hex_str(_i) + "lastgid", ds_map_find_value(_dm_ts_info, hex_str(_i) + "firstgid") + (val(ds_map_find_value(g.dm_tileset, _ts_name + "_Tile" + "_Count"), 256) - 1));
                            break;
                        }
                        _ts_name = _char + _ts_name;
                    }
                    _j--;
                }
            }
        }
        _encoded = json_encode(_dm_ts_info);
        ds_map_destroy(_dm_ts_info);
        _dm_ts_info = undefined;
    }
}
return _encoded;
