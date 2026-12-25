var _scene_liquid_layer_count = 0;
var _dm_file_data = undefined;
repeat (2)
{
    sdm("");
}
var _COUNT1 = ds_list_size(g.dl_AREA_NAME);
for (var _i = 0; _i < _COUNT1; _i++)
{
    var _area = ds_list_find_value(g.dl_AREA_NAME, _i);
    for (var _j = 0; _j < 256; _j++)
    {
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
        _dm_file_data = json_decode(_file_data);
        if (_dm_file_data != -1)
        {
            _scene_liquid_layer_count = 0;
            var _dl_layer_data = val(ds_map_find_value(_dm_file_data, "layers"));
            var _layer_count = ds_list_size(_dl_layer_data);
            for (var _k = 0; _k < _layer_count; _k++)
            {
                var _dm_layer_data = ds_list_find_value(_dl_layer_data, _k);
                var _layer_name = ds_map_find_value(_dm_layer_data, "name");
                _layer_name = string(_layer_name);
                if (!string_pos("LIQUID_", _layer_name))
                {
                    continue;
                }
                _scene_liquid_layer_count++;
                sdm(_file_name1 + ". " + _layer_name);
            }
            ds_map_destroy(_dm_file_data);
            _dm_file_data = undefined;
        }
    }
    repeat (2)
    {
        sdm("");
    }
}
repeat (2)
{
    sdm("");
}
