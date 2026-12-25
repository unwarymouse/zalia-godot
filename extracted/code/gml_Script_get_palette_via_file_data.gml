var _arg = -1;
var _data = argument[++_arg];
var _palette1 = undefined;
if (!is_string(_data))
{
    var _SCENE_NAME;
    if (argument_count > (_arg + 1) && is_string(argument[++_arg]))
    {
        _SCENE_NAME = argument[_arg];
    }
    else
    {
        _SCENE_NAME = g.rm_name;
    }
    var _QUEST_NUM;
    if (argument_count > (_arg + 1))
    {
        _QUEST_NUM = argument[++_arg];
    }
    else
    {
        _QUEST_NUM = g.file_data_quest_num;
    }
    _data = rm_get_file_data(_SCENE_NAME, _QUEST_NUM);
    if (is_undefined(_data))
    {
        return _palette1;
    }
}
var _palette2 = undefined;
var _dm_FILE = json_decode(_data);
if (_dm_FILE != -1)
{
    var _dl_layer = ds_map_find_value(_dm_FILE, "layers");
    if (!is_undefined(_dl_layer))
    {
        var _tsrc = 0;
        var _data_system_ver = 3;
        var _LAYER_COUNT = ds_list_size(_dl_layer);
        for (var _i = 0; _i < _LAYER_COUNT; _i++)
        {
            var _dm_layer = ds_list_find_value(_dl_layer, _i);
            var _layer_name = val(ds_map_find_value(_dm_layer, "name"), "");
            if (string_pos("tile_data_system", _layer_name) || string_pos("palette-v.", _layer_name))
            {
                _data_system_ver = str_hex(string_copy(_layer_name, string_pos("v.", _layer_name) + 2, 2));
                break;
            }
        }
        for (var _i = 0; _i < _LAYER_COUNT; _i++)
        {
            var _dm_layer = ds_list_find_value(_dl_layer, _i);
            var _layer_name = ds_map_find_value(_dm_layer, "name");
            if (!is_undefined(_layer_name) && string_pos("palette", _layer_name))
            {
                var _dl_tile = ds_map_find_value(_dm_layer, "data");
                var _clms = ds_map_find_value(_dm_FILE, "width");
                if (!is_undefined(_dl_tile) && !is_undefined(_clms))
                {
                    var _idx = 0;
                    _tsrc = 0;
                    _palette1 = "";
                    _palette2 = "";
                    var _count = val(ds_map_find_value(global.dm_pi, "BGR_Count"));
                    for (var _j = 0; _j < _count; _j++)
                    {
                        var _c_wht = p.C_WHT0;
                        var _c_red = p.C_RED0;
                        var _c_blu = p.C_BLU0;
                        var _c_grn = p.C_GRN0;
                        var _c_ylw = p.C_YLW0;
                        var _c_mgn = p.C_MGN0;
                        var _c_blk = p.C_BLK0;
                        var _c_cyn = p.C_CYN0;
                        for (var _k = 0; _k < global.COLORS_PER_PALETTE; _k++)
                        {
                            var _base_color_char = string_char_at(global.PAL_BASE_COLOR_ORDER, _k + 1);
                            _idx = (_clms * _k) + _j;
                            _idx++;
                            if (_data_system_ver < 4)
                            {
                                _idx++;
                                _idx += _clms;
                            }
                            _tsrc = ds_list_find_value(_dl_tile, _idx);
                            var _color;
                            if (_tsrc != 0)
                            {
                                _tsrc--;
                                _tsrc = abs(_tsrc & 1073741823);
                                _tsrc &= 255;
                                if (_data_system_ver >= 4)
                                {
                                    _idx = (_tsrc >> 4) & 15;
                                    _idx *= p.ColorGrid_CLMS;
                                    _idx += (_tsrc & 15);
                                    _color = color_str(ds_list_find_value(global.dl_COLOR01, _idx));
                                }
                                else
                                {
                                    _color = color_str(ds_list_find_value(p.dl_COLOR, _tsrc));
                                }
                            }
                            else if (_base_color_char == "G")
                            {
                                _color = p.C_BLK1;
                            }
                            else
                            {
                                _color = get_pal_color(p.PAL_BASE, 0, _base_color_char);
                            }
                            switch (_base_color_char)
                            {
                                case "W":
                                    _c_wht = _color;
                                    break;
                                case "R":
                                    _c_red = _color;
                                    break;
                                case "B":
                                    _c_blu = _color;
                                    break;
                                case "G":
                                    _c_grn = _color;
                                    break;
                                case "Y":
                                    _c_ylw = _color;
                                    break;
                                case "M":
                                    _c_mgn = _color;
                                    break;
                                case "K":
                                    _c_blk = _color;
                                    break;
                                case "C":
                                    _c_cyn = _color;
                                    break;
                            }
                        }
                        _palette1 = build_pal(_c_wht, _c_red, _c_blu, _c_grn, _c_ylw, _c_mgn, _c_blk, _c_cyn);
                        _palette2 += _palette1;
                    }
                }
            }
            if (!is_undefined(_palette2))
            {
                break;
            }
        }
    }
    ds_map_destroy(_dm_FILE);
    _dm_FILE = undefined;
}
return _palette2;
