var _dl_tsrc = ds_list_create();
var _dl_tsrc1 = ds_list_create();
var _dl_tiles1 = ds_list_create();
var _dl_areas = ds_list_create();
ds_list_copy(_dl_areas, g.dl_AREA_NAME);
if (ds_list_find_index(_dl_areas, "_Title_") == -1)
{
    ds_list_insert(_dl_areas, 0, "_Title_");
}
var _RULE = 0;
var _TS_NAME = "ts_DungeonAlt06";
ds_list_add(_dl_tsrc, 235, 251);
repeat (2)
{
    sdm("");
}
var _COUNT1 = ds_list_size(_dl_areas);
var _dl_ts_data, _dm_ts_data;
for (var _i = 0; _i < _COUNT1; _i++)
{
    var _area = ds_list_find_value(_dl_areas, _i);
    for (var _j = 0; _j < 256; _j++)
    {
        _file_has_ts = 0;
        var _file_name1 = string_lettersdigits(_area);
        _file_name1 += "_";
        _file_name1 += string_repeat("0", _j < 100);
        _file_name1 += string_repeat("0", _j < 10);
        _file_name1 += string(_j);
        var _file_name = "rm_tile_data";
        _file_name += "/";
        _file_name += string_lettersdigits(_area);
        _file_name += "/";
        _file_name += _file_name1;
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
        var _ts_idx = -1;
        var _ts_name = "";
        _dl_ts_data = ds_map_find_value(_file_data, "tilesets");
        var _count = ds_list_size(_dl_ts_data);
        for (var _k = 0; _k < _count; _k++)
        {
            _dm_ts_data = ds_list_find_value(_dl_ts_data, _k);
            var _str = ds_map_find_value(_dm_ts_data, "source");
            var _pos = string_pos(_TS_NAME, _str);
            if (_pos)
            {
                if (_RULE == 1 && string_pos("WRB", _str))
                {
                    break;
                }
                _ts_idx = _k;
                _ts_name = string_copy(_str, _pos, string_pos(".tsx", _str) - _pos);
                break;
            }
        }
        if (_ts_idx == -1)
        {
            continue;
        }
        ds_list_clear(_dl_tsrc1);
        ds_list_clear(_dl_tiles1);
        var _dl_layer_data = val(ds_map_find_value(_file_data, "layers"));
        var _layer_count = ds_list_size(_dl_layer_data);
        for (var _k = 0; _k < _layer_count; _k++)
        {
            var _tsrc_found = 0;
            var _dm_layer_data = ds_list_find_value(_dl_layer_data, _k);
            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
            _layer_name = string(_layer_name);
            if (string_pos("BG0", _layer_name) || string_pos("FG0", _layer_name))
            {
                if (string_pos("BG0", _layer_name))
                {
                    var _layer = string_copy(_layer_name, string_pos("BG0", _layer_name), 4);
                }
                else
                {
                    var _layer = string_copy(_layer_name, string_pos("FG0", _layer_name), 4);
                }
                var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
                var _tile_count = ds_list_size(_dl_tile);
                for (var _m = 0; _m < _tile_count; _m++)
                {
                    var _tile_data = ds_list_find_value(_dl_tile, _m);
                    if (_tile_data == 0)
                    {
                        continue;
                    }
                    _tile_data--;
                    _tile_data &= 1073741823;
                    _tile_data = abs(_tile_data);
                    var _tsrc = _tile_data & 255;
                    if (((_tile_data >> 8) & 255) == _ts_idx && ds_list_find_index(_dl_tsrc1, _tsrc) == -1)
                    {
                        if (!ds_list_size(_dl_tsrc) || ds_list_find_index(_dl_tsrc, _tsrc) != -1)
                        {
                            ds_list_add(_dl_tsrc1, _tsrc);
                            ds_list_add(_dl_tiles1, "$" + hex_str(_tsrc) + "-" + string_copy(_ts_name, string_length(_ts_name) - 2, 3));
                        }
                    }
                }
            }
        }
        _count = ds_list_size(_dl_tsrc1);
        if (_count)
        {
            ds_list_sort(_dl_tsrc1, 1);
            ds_list_sort(_dl_tiles1, 1);
            var _str = _file_name1 + ": ";
            for (var _k = 0; _k < _count; _k++)
            {
                if (_RULE == 1)
                {
                    _str += (ds_list_find_value(_dl_tiles1, _k) + ", ");
                }
                else
                {
                    _str += ("$" + hex_str(ds_list_find_value(_dl_tsrc1, _k)) + ", ");
                }
            }
            sdm(_str);
        }
    }
}
repeat (2)
{
    sdm("");
}
ds_list_destroy(_dl_ts_data);
_dl_ts_data = undefined;
ds_map_destroy(_dm_ts_data);
_dm_ts_data = undefined;
ds_list_destroy(_dl_tsrc);
_dl_tsrc = undefined;
ds_list_destroy(_dl_tsrc1);
_dl_tsrc1 = undefined;
ds_list_destroy(_dl_tiles1);
_dl_tiles1 = undefined;
ds_list_destroy(_dl_areas);
_dl_areas = undefined;
