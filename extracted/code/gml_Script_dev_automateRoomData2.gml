var _dm_file = 0;
var _STR1 = "***********************";
var _STR2 = "----------------------------";
repeat (1)
{
    sdm("");
}
sdm("// ------- AUTOMATED CODE FOR SCENE DIMENSIONS INIT DATA STARTS HERE -------");
var _AREA_COUNT = ds_list_size(g.dl_AREA_NAME);
for (var _i = 0; _i < _AREA_COUNT; _i++)
{
    var _area = ds_list_find_value(g.dl_AREA_NAME, _i);
    sdm("// " + _STR1 + "  " + _area + "  " + _STR1);
    sdm("// -------------------------------------------------------------");
    repeat (2)
    {
        sdm("");
    }
    for (var _j = 0; _j < 256; _j++)
    {
        var _area_file_num_ = string_repeat("0", 3 - string_length(string(_j)));
        _area_file_num_ += string(_j);
        sdm("//  " + _STR2 + "  " + _area_file_num_ + "  " + _STR2);
        var _file_name = string_letters(_area);
        _file_name += "_";
        _file_name += _area_file_num_;
        var _file = "rm_tile_data";
        _file += "/";
        _file += string_letters(_area);
        _file += "/";
        _file += _file_name;
        _file += ".json";
        if (file_exists(_file))
        {
            _file = file_text_open_read(_file);
            var _file_data = "";
            while (!file_text_eof(_file))
            {
                _file_data += file_text_readln(_file);
            }
            file_text_close(_file);
            _dm_file = json_decode(_file_data);
            var _rm_w = val(ds_map_find_value(_dm_file, "width"));
            var _rm_h = val(ds_map_find_value(_dm_file, "height"));
            _rm_w = _rm_w << 3;
            _rm_h = _rm_h << 3;
            sdm("global.dm_scene_wh[?'" + _file_name + "'+STR_Width ] = $" + hex_str(_rm_w) + ";");
            sdm("global.dm_scene_wh[?'" + _file_name + "'+STR_Height] = $" + hex_str(_rm_h) + ";");
            ds_map_destroy(_dm_file);
            _dm_file = undefined;
        }
        repeat (1)
        {
            sdm("");
        }
    }
    if (_i < (_AREA_COUNT - 1))
    {
        repeat (8)
        {
            sdm("");
        }
    }
}
sdm("// ------- AUTOMATED CODE FOR SCENE DIMENSIONS INIT DATA ENDS HERE -------");
var _exists = variable_instance_exists(id, "_dm_file");
if (_exists)
{
    _exists = !is_undefined(_dm_file);
}
if (_exists)
{
    _exists = ds_exists(_dm_file, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(_dm_file);
}
if (_exists)
{
    _dm_file = undefined;
}
