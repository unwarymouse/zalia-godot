var _file_has_ts = 0;
var _dm1 = ds_map_create();
var _COUNT1 = ds_list_size(g.dl_AREA_NAME);
var _dl_ts_data, _dm_ts_data;
for (var _i = 0; _i < _COUNT1; _i++)
{
    var _area = ds_list_find_value(g.dl_AREA_NAME, _i);
    for (var _j = 0; _j < 256; _j++)
    {
        _file_has_ts = 0;
        var _file_name = "rm_tile_data";
        _file_name += "/";
        _file_name += string_lettersdigits(_area);
        _file_name += "/";
        _file_name += string_lettersdigits(_area);
        _file_name += "_";
        _file_name += string_repeat("0", _j < 100);
        _file_name += string_repeat("0", _j < 10);
        _file_name += string(_j);
        _file_name += ".json";
        if (!file_exists(_file_name))
        {
            continue;
        }
        var _file_data = "";
        var _file = file_text_open_read(_file_name);
        while (!file_text_eof(_file))
        {
            _file_data += file_text_readln(_file);
        }
        file_text_close(_file);
        _file_data = json_decode(_file_data);
        _dl_ts_data = ds_map_find_value(_file_data, "tilesets");
        var _count = ds_list_size(_dl_ts_data);
        for (var _k = 0; _k < _count; _k++)
        {
            _dm_ts_data = ds_list_find_value(_dl_ts_data, _k);
            var _str = ds_map_find_value(_dm_ts_data, "source");
            if (!string_pos("Natural", _str) && !string_pos("Man_made", _str) && !string_pos("ManMade", _str))
            {
                continue;
            }
            var _ts_name = undefined;
            var _m = string_length(_str);
            while (_m >= 1)
            {
                var _char = string_char_at(_str, _m);
                if (_char == "/")
                {
                    _ts_name = strR(_str, _m + 1);
                    _ts_name = string_copy(_ts_name, 1, string_length(_ts_name) - 4);
                    break;
                }
                _m--;
            }
            if (is_undefined(_ts_name))
            {
                continue;
            }
            if (string_pos("WRB", _ts_name))
            {
                continue;
            }
            _file_has_ts = 1;
            sdm(_file_name + ": " + _ts_name);
        }
        if (_file_has_ts)
        {
            sdm("");
        }
    }
    sdm("");
    sdm("");
    sdm("");
}
ds_list_destroy(_dl_ts_data);
_dl_ts_data = undefined;
ds_map_destroy(_dm_ts_data);
_dm_ts_data = undefined;
ds_map_destroy(_dm1);
_dm1 = undefined;
