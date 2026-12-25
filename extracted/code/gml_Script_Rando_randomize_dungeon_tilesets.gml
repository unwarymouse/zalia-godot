global.RandoDungeonTilesets_enabled = DungeonTileset_WILL_RANDOMIZE;
save_game_pref();
random_set_seed(Rando_SEED);
ds_list_clear(dl_list1);
ds_list_add(dl_list1, 15);
ds_list_add(dl_list1, 16);
ds_list_add(dl_list1, 17);
ds_list_add(dl_list1, 18);
ds_list_add(dl_list1, 19);
ds_list_add(dl_list1, 20);
ds_list_add(dl_list1, 21);
ds_list_clear(dl_list2);
ds_list_copy(dl_list2, dl_list1);
ds_list_add(dl_list2, 23);
ds_list_add(dl_list2, 24);
ds_list_add(dl_list2, 25);
ds_list_add(dl_list2, 26);
ds_list_add(dl_list2, 27);
ds_list_add(dl_list2, 28);
ds_list_add(dl_list2, 29);
ds_list_add(dl_list2, 30);
ds_list_add(dl_list2, 6);
ds_list_clear(dl_list3);
var _datakey = "_User_Custom_Dungeon_Tileset_";
var _count = val(ds_map_find_value(g.dm_tileset, _datakey + "_Count"));
if (_count)
{
    for (_i = 1; _i <= _count; _i++)
    {
        var _background = ds_map_find_value(g.dm_tileset, _datakey + hex_str(_i) + "_Asset");
        if (!is_undefined(_background) && background_exists(_background))
        {
            ds_list_add(dl_list3, _background);
        }
    }
    if (ds_list_size(dl_list3))
    {
        ds_list_shuffle(dl_list2);
        var _count1 = ds_list_size(dl_list1) - ds_list_size(dl_list3);
        for (_i = 0; _i < _count1; _i++)
        {
            ds_list_add(dl_list3, ds_list_find_value(dl_list2, _i));
        }
        ds_list_copy(dl_list2, dl_list3);
    }
}
ds_list_shuffle(dl_list2);
var _i = ds_list_size(dl_list1) - 1;
while (_i >= 0)
{
    _datakey = "_Rando_Tileset_" + background_get_name(ds_list_find_value(dl_list1, _i));
    ds_map_set(dm_save_data_dungeon_tileset, _datakey, ds_list_find_value(dl_list2, _i));
    _i--;
}
if (global.WallStyle01Tiles_MAIN || global.WallStyle02Tiles_MAIN)
{
    var _wall_type_data_was_set = 0;
    var _TEXTURE_IDX = irandom(4);
    var _TS_OFFSET = val(ds_map_find_value(global.WallStyle01_dm, "_Textures_Offset")) * _TEXTURE_IDX;
    var _wall_styles_datakey1 = "_WallStyle01";
    var _TS_IDX = ds_list_find_index(g.dl_tileset, 36) << 8;
    var _TSRC_DEF = 8;
    var _dg_wall_type = ds_grid_create(0, 0);
    var _dg_new_tsrc = ds_grid_create(0, 0);
    var _dl_areas = ds_list_create();
    ds_list_add(_dl_areas, "_PalcA_", "_PalcB_", "_PalcC_", "_PalcD_", "_PalcE_", "_PalcF_", "_PalcG_");
    var _dl_CORNER_TOPLFT = ds_list_create();
    ds_list_add(_dl_CORNER_TOPLFT, 0, 4, 76, 78, 96, 100);
    var _dl_CORNER_TOPRGT = ds_list_create();
    ds_list_add(_dl_CORNER_TOPRGT, 3, 7, 77, 79, 99, 103);
    var _dl_CORNER_BTMLFT = ds_list_create();
    ds_list_add(_dl_CORNER_BTMLFT, 48, 52, 112, 116, 124, 126);
    var _dl_CORNER_BTMRGT = ds_list_create();
    ds_list_add(_dl_CORNER_BTMRGT, 51, 55, 115, 119, 125, 127);
    var _dl_SIDE_TOP = ds_list_create();
    ds_list_add(_dl_SIDE_TOP, 1, 2, 5, 6, 64, 65, 97, 98, 101, 102, 104, 105);
    var _dl_SIDE_BTM = ds_list_create();
    ds_list_add(_dl_SIDE_BTM, 49, 50, 53, 54, 82, 83, 113, 114, 117, 118, 120, 121);
    var _dl_SIDE_LFT = ds_list_create();
    ds_list_add(_dl_SIDE_LFT, 16, 20, 32, 36, 68, 84, 92, 94, 106, 108, 110, 122);
    var _dl_SIDE_RGT = ds_list_create();
    ds_list_add(_dl_SIDE_RGT, 19, 23, 35, 39, 71, 87, 93, 95, 107, 109, 111, 123);
    var _dl_FILL = ds_list_create();
    ds_list_add(_dl_FILL, 8, 9, 10, 11, 12, 13, 14, 15);
    ds_list_add(_dl_FILL, 17, 18, 21, 22, 24, 25, 26, 27, 28, 29, 30, 31);
    ds_list_add(_dl_FILL, 33, 34, 37, 38, 40, 41, 42, 43, 44, 45, 46, 47);
    ds_list_add(_dl_FILL, 56, 57, 58, 59, 60, 61, 62, 63);
    ds_list_add(_dl_FILL, 66, 67, 69, 70, 72, 73, 74, 75);
    ds_list_add(_dl_FILL, 80, 81, 85, 86, 88, 89, 90, 91);
    if (global.WallStyle01Tiles_MAIN && irandom(ds_list_size(dl_list2)) < ds_list_size(dl_list1))
    {
        var _area = ds_list_find_value(_dl_areas, irandom(ds_list_size(_dl_areas) - 1));
        ds_list_delete(_dl_areas, ds_list_find_index(_dl_areas, _area));
        var _old_ts_name;
        switch (_area)
        {
            case "_PalcA_":
                _old_ts_name = background_get_name(ts_DungeonA01);
                break;
            case "_PalcB_":
                _old_ts_name = background_get_name(ts_DungeonB01);
                break;
            case "_PalcC_":
                _old_ts_name = background_get_name(ts_DungeonC01);
                break;
            case "_PalcD_":
                _old_ts_name = background_get_name(ts_DungeonD01);
                break;
            case "_PalcE_":
                _old_ts_name = background_get_name(ts_DungeonE01);
                break;
            case "_PalcF_":
                _old_ts_name = background_get_name(ts_DungeonF01);
                break;
            case "_PalcG_":
                _old_ts_name = background_get_name(ts_DungeonG01);
                break;
        }
        _wall_styles_datakey1 = "_WallStyle01";
        show_debug_message("");
        show_debug_message(_wall_styles_datakey1 + " Dungeon = " + _area);
        show_debug_message("");
        for (_i = 0; _i < 256; _i++)
        {
            _wall_type_data_was_set = 0;
            ds_grid_resize(_dg_wall_type, 0, 0);
            ds_grid_clear(_dg_wall_type, 0);
            ds_grid_resize(_dg_new_tsrc, 0, 0);
            ds_grid_clear(_dg_new_tsrc, 0);
            var _file_name1 = string_lettersdigits(_area);
            _file_name1 += "_";
            _file_name1 += string_repeat("0", _i < 100);
            _file_name1 += string_repeat("0", _i < 10);
            _file_name1 += string(_i);
            var _data = ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_Wall" + "_Part" + "_Data");
            if (!is_undefined(_data))
            {
                ds_grid_read(_dg_wall_type, _data);
                _wall_type_data_was_set = 1;
            }
            else
            {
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
                var _dm_file_data = json_decode(_file_data);
                if (_dm_file_data != -1)
                {
                    var _ts_idx = -1;
                    var _ts_name = "";
                    var _dl_ts_data = ds_map_find_value(_dm_file_data, "tilesets");
                    var _TILESET_COUNT = ds_list_size(_dl_ts_data);
                    for (var _j = 0; _j < _TILESET_COUNT; _j++)
                    {
                        var _dm_ts_data = ds_list_find_value(_dl_ts_data, _j);
                        _data = ds_map_find_value(_dm_ts_data, "source");
                        var _pos = string_pos(_old_ts_name, _data);
                        if (_pos)
                        {
                            _ts_idx = _j;
                            _ts_name = string_copy(_data, _pos, string_pos(".tsx", _data) - _pos);
                            break;
                        }
                    }
                    if (_ts_idx != -1)
                    {
                        var _scene_clms = ds_map_find_value(_dm_file_data, "width");
                        var _scene_rows = ds_map_find_value(_dm_file_data, "height");
                        var _dl_layer_data = val(ds_map_find_value(_dm_file_data, "layers"));
                        ds_grid_resize(_dg_wall_type, _scene_clms, _scene_rows);
                        ds_grid_clear(_dg_wall_type, 0);
                        var _LAYER_COUNT = ds_list_size(_dl_layer_data);
                        for (var _j = 0; _j < _LAYER_COUNT; _j++)
                        {
                            var _dm_layer_data = ds_list_find_value(_dl_layer_data, _j);
                            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
                            _layer_name = string(_layer_name);
                            if (string_pos("FGWALL01_01", _layer_name))
                            {
                                var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
                                var _TILE_COUNT = ds_list_size(_dl_tile);
                                for (var _k = 0; _k < _TILE_COUNT; _k++)
                                {
                                    var _clm = _k % _scene_clms;
                                    var _row = _k div _scene_clms;
                                    var _tile_data = ds_list_find_value(_dl_tile, _k);
                                    if (_tile_data == 0)
                                    {
                                        continue;
                                    }
                                    _tile_data--;
                                    _tile_data &= 1073741823;
                                    _tile_data = abs(_tile_data);
                                    var _tsrc = _tile_data & 255;
                                    if (((_tile_data >> 8) & 255) == _ts_idx)
                                    {
                                        if (ds_list_find_index(_dl_CORNER_TOPLFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 10);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_TOPRGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 9);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_BTMLFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 6);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_BTMRGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 5);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_TOP, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 8);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_BTM, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 4);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_LFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 2);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_RGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 1);
                                        }
                                        else if (ds_list_find_index(_dl_FILL, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 16);
                                        }
                                        if (ds_grid_get(_dg_wall_type, _clm, _row) != 0)
                                        {
                                            _wall_type_data_was_set = 1;
                                            ds_map_set(dm_save_data_dungeon_tileset, _wall_styles_datakey1 + _file_name1 + _layer_name, 1);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    ds_map_destroy(_dm_file_data);
                    _dm_file_data = undefined;
                }
            }
            if (_wall_type_data_was_set)
            {
                var _scene_clms = ds_grid_width(_dg_wall_type);
                var _scene_rows = ds_grid_height(_dg_wall_type);
                ds_grid_resize(_dg_new_tsrc, _scene_clms, _scene_rows);
                ds_grid_clear(_dg_new_tsrc, 0);
                var _clm_xl = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Clm" + "_XL"));
                var _clm_xr = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Clm" + "_XR"), _scene_clms);
                var _row_yt = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Row" + "_YT"));
                var _row_yb = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Row" + "_YB"), _scene_rows);
                for (var _j = _row_yt; _j < _row_yb; _j++)
                {
                    for (var _k = _clm_xl; _k < _clm_xr; _k++)
                    {
                        var _wall_type = ds_grid_get(_dg_wall_type, _k, _j);
                        if (_wall_type && !ds_grid_get(_dg_new_tsrc, _k, _j))
                        {
                            var _dk_wall_piece_shape = "S";
                            if (irandom(15))
                            {
                                if (irandom(1) && _scene_clms > (_k + 1) && ds_grid_get(_dg_wall_type, _k + 1, _j) && !ds_grid_get(_dg_new_tsrc, _k + 1, _j))
                                {
                                    _dk_wall_piece_shape = "H";
                                }
                                else if (_scene_rows > (_j + 1) && ds_grid_get(_dg_wall_type, _k, _j + 1) && !ds_grid_get(_dg_new_tsrc, _k, _j + 1))
                                {
                                    _dk_wall_piece_shape = "V";
                                }
                            }
                            var _val2;
                            switch (_dk_wall_piece_shape)
                            {
                                case "S":
                                    _val3 = 1;
                                    _val2 = 0;
                                    break;
                                case "H":
                                    _val3 = 2;
                                    _val2 = 0;
                                    for (var _m = _val3; _m < (_val3 + 2); _m++)
                                    {
                                        if (_scene_clms <= (_k + _m) || !ds_grid_get(_dg_wall_type, _k + _m, _j) || ds_grid_get(_dg_new_tsrc, _k + _m, _j))
                                        {
                                            break;
                                        }
                                        _val2++;
                                    }
                                    break;
                                case "V":
                                    _val3 = 2;
                                    _val2 = 0;
                                    for (var _m = _val3; _m < (_val3 + 2); _m++)
                                    {
                                        if (_scene_rows <= (_j + _m) || !ds_grid_get(_dg_wall_type, _k, _j + _m) || ds_grid_get(_dg_new_tsrc, _k, _j + _m))
                                        {
                                            break;
                                        }
                                        _val2++;
                                    }
                                    break;
                            }
                            var _length = _val3 + irandom(_val2);
                            for (var _m = 0; _m < _length; _m++)
                            {
                                var _dk_wall_piece_section;
                                if (_m == 0)
                                {
                                    _dk_wall_piece_section = "0";
                                }
                                else if (_m == (_length - 1))
                                {
                                    _dk_wall_piece_section = "2";
                                }
                                else
                                {
                                    _dk_wall_piece_section = "1";
                                }
                                var _p = 0;
                                var _q = 0;
                                switch (_dk_wall_piece_shape)
                                {
                                    case "H":
                                        _p = _m;
                                        break;
                                    case "V":
                                        _q = _m;
                                        break;
                                }
                                _wall_type = ds_grid_get(_dg_wall_type, _k + _p, _j + _q);
                                var _tsrc = val(ds_map_find_value(global.WallStyle01_dm, "_TSRC_Shape" + _dk_wall_piece_shape + "_Tile" + _dk_wall_piece_section + "_Wall" + hex_str(_wall_type)), _TSRC_DEF);
                                _tsrc += _TS_OFFSET;
                                ds_grid_set(_dg_new_tsrc, _k + _p, _j + _q, _TS_IDX | _tsrc);
                            }
                        }
                    }
                }
                ds_map_set(dm_save_data_dungeon_tileset, _wall_styles_datakey1 + _file_name1, ds_grid_write(_dg_new_tsrc));
            }
        }
    }
    if (global.WallStyle02Tiles_MAIN && irandom(ds_list_size(dl_list2)) < ds_list_size(dl_list1))
    {
        var _area = ds_list_find_value(_dl_areas, irandom(ds_list_size(_dl_areas) - 1));
        ds_list_delete(_dl_areas, ds_list_find_index(_dl_areas, _area));
        var _old_ts_name;
        switch (_area)
        {
            case "_PalcA_":
                _old_ts_name = background_get_name(ts_DungeonA01);
                break;
            case "_PalcB_":
                _old_ts_name = background_get_name(ts_DungeonB01);
                break;
            case "_PalcC_":
                _old_ts_name = background_get_name(ts_DungeonC01);
                break;
            case "_PalcD_":
                _old_ts_name = background_get_name(ts_DungeonD01);
                break;
            case "_PalcE_":
                _old_ts_name = background_get_name(ts_DungeonE01);
                break;
            case "_PalcF_":
                _old_ts_name = background_get_name(ts_DungeonF01);
                break;
            case "_PalcG_":
                _old_ts_name = background_get_name(ts_DungeonG01);
                break;
        }
        _wall_styles_datakey1 = "_WallStyle02";
        show_debug_message("");
        show_debug_message(_wall_styles_datakey1 + " Dungeon = " + _area);
        show_debug_message("");
        for (_i = 0; _i < 256; _i++)
        {
            _wall_type_data_was_set = 0;
            ds_grid_resize(_dg_wall_type, 0, 0);
            ds_grid_clear(_dg_wall_type, 0);
            ds_grid_resize(_dg_new_tsrc, 0, 0);
            ds_grid_clear(_dg_new_tsrc, 0);
            var _file_name1 = string_lettersdigits(_area);
            _file_name1 += "_";
            _file_name1 += string_repeat("0", _i < 100);
            _file_name1 += string_repeat("0", _i < 10);
            _file_name1 += string(_i);
            var _data = ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_Wall" + "_Part" + "_Data");
            if (!is_undefined(_data))
            {
                ds_grid_read(_dg_wall_type, _data);
                _wall_type_data_was_set = 1;
            }
            else
            {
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
                var _dm_file_data = json_decode(_file_data);
                if (_dm_file_data != -1)
                {
                    var _ts_idx = -1;
                    var _ts_name = "";
                    var _dl_ts_data = ds_map_find_value(_dm_file_data, "tilesets");
                    var _TILESET_COUNT = ds_list_size(_dl_ts_data);
                    for (var _j = 0; _j < _TILESET_COUNT; _j++)
                    {
                        var _dm_ts_data = ds_list_find_value(_dl_ts_data, _j);
                        _data = ds_map_find_value(_dm_ts_data, "source");
                        var _pos = string_pos(_old_ts_name, _data);
                        if (_pos)
                        {
                            _ts_idx = _j;
                            _ts_name = string_copy(_data, _pos, string_pos(".tsx", _data) - _pos);
                            break;
                        }
                    }
                    if (_ts_idx != -1)
                    {
                        var _scene_clms = ds_map_find_value(_dm_file_data, "width");
                        var _scene_rows = ds_map_find_value(_dm_file_data, "height");
                        var _dl_layer_data = val(ds_map_find_value(_dm_file_data, "layers"));
                        ds_grid_resize(_dg_wall_type, _scene_clms, _scene_rows);
                        ds_grid_clear(_dg_wall_type, 0);
                        var _LAYER_COUNT = ds_list_size(_dl_layer_data);
                        for (var _j = 0; _j < _LAYER_COUNT; _j++)
                        {
                            var _dm_layer_data = ds_list_find_value(_dl_layer_data, _j);
                            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
                            _layer_name = string(_layer_name);
                            if (string_pos("FGWALL01_01", _layer_name))
                            {
                                var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
                                var _TILE_COUNT = ds_list_size(_dl_tile);
                                for (var _k = 0; _k < _TILE_COUNT; _k++)
                                {
                                    var _clm = _k % _scene_clms;
                                    var _row = _k div _scene_clms;
                                    var _tile_data = ds_list_find_value(_dl_tile, _k);
                                    if (_tile_data == 0)
                                    {
                                        continue;
                                    }
                                    _tile_data--;
                                    _tile_data &= 1073741823;
                                    _tile_data = abs(_tile_data);
                                    var _tsrc = _tile_data & 255;
                                    if (((_tile_data >> 8) & 255) == _ts_idx)
                                    {
                                        if (ds_list_find_index(_dl_CORNER_TOPLFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 10);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_TOPRGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 9);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_BTMLFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 6);
                                        }
                                        else if (ds_list_find_index(_dl_CORNER_BTMRGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 5);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_TOP, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 8);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_BTM, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 4);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_LFT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 2);
                                        }
                                        else if (ds_list_find_index(_dl_SIDE_RGT, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 1);
                                        }
                                        else if (ds_list_find_index(_dl_FILL, _tsrc) != -1)
                                        {
                                            ds_grid_set(_dg_wall_type, _clm, _row, 16);
                                        }
                                        if (ds_grid_get(_dg_wall_type, _clm, _row) != 0)
                                        {
                                            _wall_type_data_was_set = 1;
                                            ds_map_set(dm_save_data_dungeon_tileset, _wall_styles_datakey1 + _file_name1 + _layer_name, 1);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    ds_map_destroy(_dm_file_data);
                    _dm_file_data = undefined;
                }
            }
            if (_wall_type_data_was_set)
            {
                var _scene_clms = ds_grid_width(_dg_wall_type);
                var _scene_rows = ds_grid_height(_dg_wall_type);
                ds_grid_resize(_dg_new_tsrc, _scene_clms, _scene_rows);
                var _clm_xl = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Clm" + "_XL"));
                var _clm_xr = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Clm" + "_XR"), _scene_clms);
                var _row_yt = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Row" + "_YT"));
                var _row_yb = val(ds_map_find_value(global.dm_scene_wall_data, _file_name1 + "_FGWALL" + "_Row" + "_YB"), _scene_rows);
                for (var _j = _row_yt; _j < _row_yb; _j++)
                {
                    for (var _k = _clm_xl; _k < _clm_xr; _k++)
                    {
                        var _wall_type = ds_grid_get(_dg_wall_type, _k, _j);
                        if (_wall_type && !ds_grid_get(_dg_new_tsrc, _k, _j))
                        {
                            var _block_clms = irandom(3) + 2;
                            var _block_rows = irandom(3) + 2;
                            var _clms1 = 0;
                            for (var _q = 0; _q < _block_clms; _q++)
                            {
                                if (_scene_clms <= (_k + _q) || !ds_grid_get(_dg_wall_type, _k + _q, _j) || ds_grid_get(_dg_new_tsrc, _k + _q, _j))
                                {
                                    break;
                                }
                                if (_q && ds_grid_get(_dg_wall_type, _k + _q, _j) & 2)
                                {
                                    break;
                                }
                                _clms1 = _q + 1;
                            }
                            var _rows1 = 0;
                            for (var _p = 0; _p < _block_rows; _p++)
                            {
                                if (_scene_rows <= (_j + _p) || !ds_grid_get(_dg_wall_type, (_k + _clms1) - 1, _j + _p) || ds_grid_get(_dg_new_tsrc, (_k + _clms1) - 1, _j + _p) || !ds_grid_get(_dg_wall_type, _k, _j + _p) || ds_grid_get(_dg_new_tsrc, _k, _j + _p))
                                {
                                    break;
                                }
                                if (_p)
                                {
                                    if (ds_grid_get(_dg_wall_type, (_k + _clms1) - 1, _j + _p) & 8 || ds_grid_get(_dg_wall_type, _k, _j + _p) & 8)
                                    {
                                        break;
                                    }
                                }
                                _rows1 = _p + 1;
                            }
                            var _rows2 = 0;
                            for (var _p = 0; _p < _block_rows; _p++)
                            {
                                if (_scene_rows <= (_j + _p) || !ds_grid_get(_dg_wall_type, _k, _j + _p) || ds_grid_get(_dg_new_tsrc, _k, _j + _p))
                                {
                                    break;
                                }
                                if (_p && ds_grid_get(_dg_wall_type, _k, _j + _p) & 8)
                                {
                                    break;
                                }
                                _rows2 = _p + 1;
                            }
                            var _clms2 = 0;
                            for (var _q = 0; _q < _block_clms; _q++)
                            {
                                if (_scene_clms <= (_k + _q) || !ds_grid_get(_dg_wall_type, _k + _q, (_j + _rows2) - 1) || ds_grid_get(_dg_new_tsrc, _k + _q, (_j + _rows2) - 1) || !ds_grid_get(_dg_wall_type, _k + _q, _j) || ds_grid_get(_dg_new_tsrc, _k + _q, _j))
                                {
                                    break;
                                }
                                if (_q)
                                {
                                    if (ds_grid_get(_dg_wall_type, _k + _q, (_j + _rows2) - 1) & 2 || ds_grid_get(_dg_wall_type, _k + _q, _j) & 2)
                                    {
                                        break;
                                    }
                                }
                                _clms2 = _q + 1;
                            }
                            if ((_clms1 * _rows1) > (_clms2 * _rows2))
                            {
                                _block_clms = _clms1;
                                _block_rows = _rows1;
                            }
                            else
                            {
                                _block_clms = _clms2;
                                _block_rows = _rows2;
                            }
                            var _datakey1 = "_TSRC";
                            if (_block_clms == 1 || _block_rows == 1)
                            {
                                _datakey1 += "_Thin";
                            }
                            _datakey1 += "_Part";
                            for (var _p = 0; _p < _block_rows; _p++)
                            {
                                for (var _q = 0; _q < _block_clms; _q++)
                                {
                                    var _part_num;
                                    if (_block_clms == 1 && _block_rows == 1)
                                    {
                                        _part_num = 0;
                                    }
                                    else if (_block_clms == 1)
                                    {
                                        if (_p == 0)
                                        {
                                            _part_num = 8;
                                        }
                                        else if (_p == (_block_rows - 1))
                                        {
                                            _part_num = 4;
                                        }
                                        else
                                        {
                                            _part_num = 12;
                                        }
                                    }
                                    else if (_block_rows == 1)
                                    {
                                        if (_q == 0)
                                        {
                                            _part_num = 2;
                                        }
                                        else if (_q == (_block_clms - 1))
                                        {
                                            _part_num = 1;
                                        }
                                        else
                                        {
                                            _part_num = 3;
                                        }
                                    }
                                    else if (_q == (_block_clms - 1) && _p == (_block_rows - 1))
                                    {
                                        _part_num = 5;
                                    }
                                    else if (_q == (_block_clms - 1) && _p == 0)
                                    {
                                        _part_num = 9;
                                    }
                                    else if (_q == 0 && _p == (_block_rows - 1))
                                    {
                                        _part_num = 6;
                                    }
                                    else if (_q == 0 && _p == 0)
                                    {
                                        _part_num = 10;
                                    }
                                    else if (_q == (_block_clms - 1))
                                    {
                                        _part_num = 1;
                                    }
                                    else if (_q == 0)
                                    {
                                        _part_num = 2;
                                    }
                                    else if (_p == (_block_rows - 1))
                                    {
                                        _part_num = 4;
                                    }
                                    else if (_p == 0)
                                    {
                                        _part_num = 8;
                                    }
                                    else
                                    {
                                        _part_num = 16;
                                    }
                                    var _datakey2 = _datakey1 + hex_str(_part_num);
                                    _datakey2 += ("_Wall" + hex_str(ds_grid_get(_dg_wall_type, _k + _q, _j + _p)));
                                    ds_grid_set(_dg_new_tsrc, _k + _q, _j + _p, val(ds_map_find_value(global.WallStyle02_dm, _datakey2)));
                                }
                            }
                        }
                    }
                }
                ds_map_set(dm_save_data_dungeon_tileset, _wall_styles_datakey1 + _file_name1, ds_grid_write(_dg_new_tsrc));
            }
        }
    }
    ds_list_destroy(_dl_areas);
    _dl_areas = undefined;
    ds_grid_destroy(_dg_wall_type);
    _dg_wall_type = undefined;
    ds_grid_destroy(_dg_new_tsrc);
    _dg_new_tsrc = undefined;
    ds_list_destroy(_dl_CORNER_TOPLFT);
    _dl_CORNER_TOPLFT = undefined;
    ds_list_destroy(_dl_CORNER_TOPRGT);
    _dl_CORNER_TOPRGT = undefined;
    ds_list_destroy(_dl_CORNER_BTMLFT);
    _dl_CORNER_BTMLFT = undefined;
    ds_list_destroy(_dl_CORNER_BTMRGT);
    _dl_CORNER_BTMRGT = undefined;
    ds_list_destroy(_dl_SIDE_TOP);
    _dl_SIDE_TOP = undefined;
    ds_list_destroy(_dl_SIDE_BTM);
    _dl_SIDE_BTM = undefined;
    ds_list_destroy(_dl_SIDE_LFT);
    _dl_SIDE_LFT = undefined;
    ds_list_destroy(_dl_SIDE_RGT);
    _dl_SIDE_RGT = undefined;
    ds_list_destroy(_dl_FILL);
    _dl_FILL = undefined;
}
