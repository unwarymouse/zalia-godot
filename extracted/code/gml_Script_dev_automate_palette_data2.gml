var _dm_file = undefined;
var _STR1 = "***********************";
var _STR2 = "----------------------------";
var _STR3 = "//                         [                                      BGR1                                      ]  +  [                                      BGR2                                      ]  +  [                                      BGR3                                      ]  +  [                                      BGR4                                      ]";
var _dl_areas = ds_list_create();
ds_list_copy(_dl_areas, g.dl_AREA_NAME);
var _SINGLE_SCENE = undefined;
repeat (1)
{
    sdm("");
}
repeat (4)
{
    sdm("");
}
var _AREA_COUNT = ds_list_size(_dl_areas);
for (var _i = 0; _i < _AREA_COUNT; _i++)
{
    var _area = ds_list_find_value(_dl_areas, _i);
    sdm(_STR3);
    sdm("// " + _STR1 + "  " + _area + "  " + _STR1);
    for (var _j = 0; _j < 256; _j++)
    {
        var _area_file_num_ = string_repeat("0", 3 - string_length(string(_j)));
        _area_file_num_ += string(_j);
        sdm("//  " + _STR2 + "  " + _area_file_num_ + "  " + _STR2);
        if (!is_undefined(_SINGLE_SCENE))
        {
            _area_file_num_ = string_copy(_SINGLE_SCENE, string_length(_SINGLE_SCENE) - 2, 3);
            _area = string_copy(_SINGLE_SCENE, 1, string_length("_WestA_"));
        }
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
            if (_dm_file != -1)
            {
                var _data_system_ver = 3;
                var _dl_layer = ds_map_find_value(_dm_file, "layers");
                if (!is_undefined(_dl_layer))
                {
                    var _count = ds_list_size(_dl_layer);
                    for (var _k = 0; _k < _count; _k++)
                    {
                        var _dm_layer = ds_list_find_value(_dl_layer, _k);
                        var _layer_name = val(ds_map_find_value(_dm_layer, "name"), "");
                        if (string_pos("tile_data_system", _layer_name))
                        {
                            _data_system_ver = str_hex(string_copy(_layer_name, string_pos("v.", _layer_name) + 2, 2));
                            break;
                        }
                    }
                }
                var _palette1 = get_palette_via_file_data(_file_data);
                if (!is_undefined(_palette1))
                {
                    var _str = "_dm[?'" + _file_name + "'] = ";
                    var _palette_count = string_length(_palette1) div global.PAL_CHAR_PER_PAL;
                    for (var _k = 0; _k < _palette_count; _k++)
                    {
                        var _palette2 = string_copy(_palette1, (global.PAL_CHAR_PER_PAL * _k) + 1, global.PAL_CHAR_PER_PAL);
                        var _str2 = "build_pal(";
                        for (var _m = 0; _m < global.COLORS_PER_PALETTE; _m++)
                        {
                            var _str3 = "";
                            var _color1 = string_copy(_palette2, (global.PAL_CHAR_PER_COLOR * _m) + 1, global.PAL_CHAR_PER_COLOR);
                            if (_color1 != C_BLK0_ || string_char_at(global.PAL_BASE_COLOR_ORDER, _m + 1) == "K")
                            {
                                switch (_color1)
                                {
                                    case C_WHT0_:
                                        _str3 = " C_WHT0_";
                                        break;
                                    case C_RED0_:
                                        _str3 = " C_RED0_";
                                        break;
                                    case C_BLU0_:
                                        _str3 = " C_BLU0_";
                                        break;
                                    case C_GRN0_:
                                        _str3 = " C_GRN0_";
                                        break;
                                    case C_YLW0_:
                                        _str3 = " C_YLW0_";
                                        break;
                                    case C_MGN0_:
                                        _str3 = " C_MGN0_";
                                        break;
                                    case C_BLK0_:
                                        _str3 = " C_BLK0_";
                                        break;
                                    case C_CYN0_:
                                        _str3 = " C_CYN0_";
                                        break;
                                }
                            }
                            if (string_length(_str3))
                            {
                                _str2 += _str3;
                            }
                            else
                            {
                                _str2 += ("'" + _color1 + "'");
                            }
                            if (_m < (global.COLORS_PER_PALETTE - 1))
                            {
                                _str2 += ",";
                            }
                        }
                        _str += _str2;
                        _str += ")";
                        if (_k < (_palette_count - 1))
                        {
                            _str += "  +  ";
                        }
                    }
                    _str += ";";
                    sdm(_str);
                }
                ds_map_destroy(_dm_file);
                _dm_file = undefined;
            }
        }
        if (!is_undefined(_SINGLE_SCENE))
        {
            exit;
        }
    }
    repeat (8)
    {
        sdm("");
    }
}
ds_list_destroy(_dl_areas);
_dl_areas = undefined;
