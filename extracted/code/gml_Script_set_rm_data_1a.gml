var _arg = 0;
var _SCENE_NAME = argument[_arg++];
var _FILE_NAME0 = argument[_arg++];
_FILE_NAME0 = string_letters(_FILE_NAME0) + "_" + string_digits(_FILE_NAME0);
var _QUEST_NUM = 1;
if (argument_count > _arg)
{
    _QUEST_NUM = clamp(argument[_arg++], 1, 2);
}
var _AREA = string_copy(_SCENE_NAME, 1, string_length("_WestA_"));
ds_map_set(g.dm_rm, _SCENE_NAME + "_FileName" + "_Quest" + hex_str(_QUEST_NUM), _FILE_NAME0);
ds_list_add(dl_used_tiled_files, _FILE_NAME0);
rm_w = val(ds_map_find_value(global.dm_scene_wh, _FILE_NAME0 + "_Width"));
rm_h = val(ds_map_find_value(global.dm_scene_wh, _FILE_NAME0 + "_Height"));
if (!rm_w || !rm_h || (global.SceneRando_ItemPositioning_METHOD == 2 && !QUICK_REINITIALIZE))
{
    if (!rm_w)
    {
        rm_w = 1024;
    }
    if (!rm_h)
    {
        rm_h = 256;
    }
    var _dm_file_data = -1;
    var _FILE_NAME1 = "rm_tile_data/" + string_copy(_FILE_NAME0, 1, 5) + "/" + _FILE_NAME0 + ".json";
    if (file_exists(_FILE_NAME1))
    {
        var _data = "";
        var _FILE = file_text_open_read(_FILE_NAME1);
        while (!file_text_eof(_FILE))
        {
            _data += file_text_readln(_FILE);
        }
        file_text_close(_FILE);
        _dm_file_data = json_decode(_data);
        if (_dm_file_data != -1)
        {
            rm_w = val(ds_map_find_value(_dm_file_data, "width"), rm_w >> 3);
            rm_w = rm_w << 3;
            rm_h = val(ds_map_find_value(_dm_file_data, "height"), rm_h >> 3);
            rm_h = rm_h << 3;
        }
    }
    if (!file_exists(_FILE_NAME1) || _dm_file_data == -1)
    {
        show_debug_message("");
        show_debug_message("************************************************************************************************");
        show_debug_message("set_rm_data_1a().  !!!! WARNING !!!!  Could not get tile data for '" + _FILE_NAME1 + "',  scene: " + _SCENE_NAME);
        show_debug_message("************************************************************************************************");
        show_debug_message("");
    }
    if (_dm_file_data != -1)
    {
        var _dl_layer_data = val(ds_map_find_value(_dm_file_data, "layers"));
        var _wall_part_data_was_set = 0;
        var _dg_wall_part_data = ds_grid_create(0, 0);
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
        var _scene_clms = ds_map_find_value(_dm_file_data, "width");
        var _scene_rows = ds_map_find_value(_dm_file_data, "height");
        var _wall_ts_idx = -1;
        var _ts_name = "";
        var _wall_ts_name = "";
        switch (_AREA)
        {
            case "_PalcA_":
                _wall_ts_name = background_get_name(ts_DungeonA01);
                break;
            case "_PalcB_":
                _wall_ts_name = background_get_name(ts_DungeonB01);
                break;
            case "_PalcC_":
                _wall_ts_name = background_get_name(ts_DungeonC01);
                break;
            case "_PalcD_":
                _wall_ts_name = background_get_name(ts_DungeonD01);
                break;
            case "_PalcE_":
                _wall_ts_name = background_get_name(ts_DungeonE01);
                break;
            case "_PalcF_":
                _wall_ts_name = background_get_name(ts_DungeonF01);
                break;
            case "_PalcG_":
                _wall_ts_name = background_get_name(ts_DungeonG01);
                break;
        }
        var _dl_ts_data = ds_map_find_value(_dm_file_data, "tilesets");
        var _TILESET_COUNT = ds_list_size(_dl_ts_data);
        for (var _i = 0; _i < _TILESET_COUNT; _i++)
        {
            var _dm_ts_data = ds_list_find_value(_dl_ts_data, _i);
            var _data = ds_map_find_value(_dm_ts_data, "source");
            var _pos = string_pos(_wall_ts_name, _data);
            if (_pos)
            {
                _wall_ts_idx = _i;
                _ts_name = string_copy(_data, _pos, string_pos(".tsx", _data) - _pos);
                break;
            }
        }
        var _LAYER_COUNT = ds_list_size(_dl_layer_data);
        for (var _i = 0; _i < _LAYER_COUNT; _i++)
        {
            var _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
            _layer_name = string(_layer_name);
            if (string_pos("FGWALL01_01", _layer_name))
            {
                if (_wall_ts_idx != -1)
                {
                    if (!ds_grid_width(_dg_wall_part_data))
                    {
                        ds_grid_resize(_dg_wall_part_data, _scene_clms, _scene_rows);
                        ds_grid_clear(_dg_wall_part_data, 0);
                    }
                    var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
                    var _tile_count = ds_list_size(_dl_tile);
                    for (var _j = 0; _j < _tile_count; _j++)
                    {
                        var _clm = _j % _scene_clms;
                        var _row = _j div _scene_clms;
                        var _tile_data = ds_list_find_value(_dl_tile, _j);
                        if (_tile_data == 0)
                        {
                            continue;
                        }
                        _tile_data--;
                        _tile_data &= 1073741823;
                        _tile_data = abs(_tile_data);
                        var _tsrc = _tile_data & 255;
                        if (((_tile_data >> 8) & 255) == _wall_ts_idx)
                        {
                            if (ds_list_find_index(_dl_CORNER_TOPLFT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 10);
                            }
                            else if (ds_list_find_index(_dl_CORNER_TOPRGT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 9);
                            }
                            else if (ds_list_find_index(_dl_CORNER_BTMLFT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 6);
                            }
                            else if (ds_list_find_index(_dl_CORNER_BTMRGT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 5);
                            }
                            else if (ds_list_find_index(_dl_SIDE_TOP, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 8);
                            }
                            else if (ds_list_find_index(_dl_SIDE_BTM, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 4);
                            }
                            else if (ds_list_find_index(_dl_SIDE_LFT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 2);
                            }
                            else if (ds_list_find_index(_dl_SIDE_RGT, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 1);
                            }
                            else if (ds_list_find_index(_dl_FILL, _tsrc) != -1)
                            {
                                ds_grid_set(_dg_wall_part_data, _clm, _row, 16);
                            }
                            if (!_wall_part_data_was_set)
                            {
                                _wall_part_data_was_set = ds_grid_get(_dg_wall_part_data, _clm, _row) != 0;
                            }
                            if (_wall_part_data_was_set)
                            {
                                ds_map_set(global.dm_scene_wall_data, "_WallStyle01" + _FILE_NAME0 + _layer_name, 1);
                                ds_map_set(global.dm_scene_wall_data, "_WallStyle02" + _FILE_NAME0 + _layer_name, 1);
                            }
                            var _datakey0 = _FILE_NAME0 + "_FGWALL";
                            if (is_undefined(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XL")))
                            {
                                ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XL", _clm);
                            }
                            else
                            {
                                ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XL", min(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XL"), _clm));
                            }
                            ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XR", max(val(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Clm" + "_XR")), _clm + 1));
                            if (is_undefined(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YT")))
                            {
                                ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YT", _row);
                            }
                            else
                            {
                                ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YT", min(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YT"), _row));
                            }
                            ds_map_set(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YB", max(val(ds_map_find_value(global.dm_scene_wall_data, _datakey0 + "_Row" + "_YB")), _row + 1));
                        }
                    }
                }
            }
            else if (string_pos("_Item_Position_Options", _layer_name) || string_pos("ItemPositions01", _layer_name))
            {
                var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
                var _tile_count = ds_list_size(_dl_tile);
                for (var _tile_idx = 0; _tile_idx < _tile_count; _tile_idx++)
                {
                    var _tile_data = ds_list_find_value(_dl_tile, _tile_idx);
                    if (_tile_data)
                    {
                        _tile_data--;
                        _tile_data &= 1073741823;
                        _tile_data = abs(_tile_data);
                        var _tsrc = _tile_data & 255;
                        if (_tsrc == 238 || _tsrc == 14)
                        {
                            var _clm = _tile_idx % (rm_w >> 3);
                            var _row = _tile_idx div (rm_w >> 3);
                            _clm++;
                            _row++;
                            var _datakey0 = _SCENE_NAME + "_Safe" + "_Item" + "_Position";
                            var _datakey1 = _datakey0 + "_Count";
                            var _num = val(ds_map_find_value(global.dm_scene_rando, _datakey1)) + 1;
                            ds_map_set(global.dm_scene_rando, _datakey1, _num);
                            _datakey1 = _datakey0 + hex_str(_num);
                            ds_map_set(global.dm_scene_rando, _datakey1 + "_XC", _clm << 3);
                            ds_map_set(global.dm_scene_rando, _datakey1 + "_YC", _row << 3);
                            switch (_tsrc)
                            {
                                case 238:
                                    ds_map_set(global.dm_scene_rando, _datakey1 + "_Conditions" + "_Type", "_None");
                                    break;
                                case 14:
                                    ds_map_set(global.dm_scene_rando, _datakey1 + "_Conditions" + "_Type", "_JUMP");
                                    break;
                            }
                        }
                    }
                }
            }
        }
        if (_wall_part_data_was_set)
        {
            ds_map_set(global.dm_scene_wall_data, _FILE_NAME0 + "_Wall" + "_Part" + "_Data", ds_grid_write(_dg_wall_part_data));
        }
        ds_map_destroy(_dm_file_data);
        _dm_file_data = undefined;
        ds_grid_destroy(_dg_wall_part_data);
        _dg_wall_part_data = undefined;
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
    ds_map_set(global.dm_scene_wh, _FILE_NAME0 + "_Width", rm_w);
    ds_map_set(global.dm_scene_wh, _FILE_NAME0 + "_Height", rm_h);
}
rm_w_ = rm_w >> 1;
rm_h_ = rm_h >> 1;
