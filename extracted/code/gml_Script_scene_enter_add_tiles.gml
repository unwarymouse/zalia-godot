var _START_TIME = current_time;
show_debug_message("");
show_debug_message("scene_enter_add_tiles() START");
if (is_undefined(g.dm_tile_file) || !ds_map_size(g.dm_tile_file))
{
    exit;
}
var _dl_layer_data = ds_map_find_value(g.dm_tile_file, "layers");
if (is_undefined(_dl_layer_data))
{
    exit;
}
var _rm_has_burnables = 0;
var _Burnable_pi = g.burnable_mgr.Burnable_PI;
var _STR_PERMUT = "PERMUT_";
var _STR_IDX = "_idx";
var _STR_NAME = "_name";
var _STR_SPEED_ = string_copy("_SPEED", 2, string_length("_SPEED") - 1) + "_";
var _STR_DIR_ = string_copy("_DIR", 2, string_length("_DIR") - 1) + "_";
var _PREFIX_LEN = string_length("BREAK_");
var _data_system_ver = 4;
var _TILE_FILE_NAME = string(val(ds_map_find_value(dm_tile_file, "_Tile_File_Name")));
var _TSRC_A1 = 72;
var _TSRC_B1 = 168;
var _offset1 = 0;
var _rm_name1, _IS_RANDOMIZED_SCENE;
if (global.SceneRando_enabled && g.rm_name != val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), g.rm_name))
{
    _rm_name1 = g.rm_name;
    _IS_RANDOMIZED_SCENE = 1;
}
else
{
    _rm_name1 = ds_map_find_value(f.dm_rando, "_Boss_Scene_Name" + g.rm_name + "_Normal");
    _IS_RANDOMIZED_SCENE = !is_undefined(_rm_name1) && g.rm_name != _rm_name1;
}
var _RANDOMIZED_TILES_DUNGEON_NAME = ds_map_find_value(global.dm_randomized_tiles01, "_Dungeon_Name");
var _CAN_USE_RANDOMIZED_TILES = global.RandoDungeonTilesets_enabled && g.dungeon_num && !is_undefined(_RANDOMIZED_TILES_DUNGEON_NAME) && _RANDOMIZED_TILES_DUNGEON_NAME == g.dungeon_name;
_CAN_USE_RANDOMIZED_TILES = 0;
var _area_name1;
if (!is_undefined(_rm_name1))
{
    _area_name1 = string_copy(_rm_name1, 1, string_length("_WestA_"));
}
else
{
    _area_name1 = g.area_name;
}
var _has_drop_spawner = 0;
var _count1 = ds_grid_width(g.dg_spawn_prio);
var _count2 = ds_grid_width(g.dg_spawn_prxm);
var _count = max(_count1, _count2);
for (_i = 0; _i < _count; _i++)
{
    if (_i < _count1 && is_ancestor(ds_grid_get(g.dg_spawn_prio, _i, 1), 123))
    {
        _has_drop_spawner = 1;
        break;
    }
    if (_i < _count2 && is_ancestor(ds_grid_get(g.dg_spawn_prxm, _i, 1), 123))
    {
        _has_drop_spawner = 1;
        break;
    }
}
room_tile_clear(room);
var _TMX_W = ds_map_find_value(g.dm_tile_file, "width");
var _TMX_H = ds_map_find_value(g.dm_tile_file, "height");
var _TMX_TILE_W = ds_map_find_value(g.dm_tile_file, "tilewidth");
var _TMX_TILE_H = ds_map_find_value(g.dm_tile_file, "tileheight");
var _dm_ts_info = get_scene_ts_data();
if (_dm_ts_info != -1)
{
    _dm_ts_info = json_decode(_dm_ts_info);
}
ds_grid_resize(global.dg_solid, _TMX_W, _TMX_H);
ds_grid_clear(global.dg_solid, 0);
ds_grid_copy(global.dg_solid_def, global.dg_solid);
global.dg_solid_w = ds_grid_width(global.dg_solid);
global.dg_solid_h = ds_grid_height(global.dg_solid);
ds_grid_resize(g.dg_RmTile_TempSolid, _TMX_W, _TMX_H);
ds_grid_clear(g.dg_RmTile_TempSolid, 0);
ds_grid_resize(g.dg_RmTile_Break, _TMX_W, _TMX_H);
ds_grid_clear(g.dg_RmTile_Break, 0);
ds_grid_copy(g.dg_RmTile_Break_def, g.dg_RmTile_Break);
ds_grid_resize(g.dg_RmTile_Liquid, _TMX_W, _TMX_H);
ds_grid_clear(g.dg_RmTile_Liquid, 0);
ds_grid_copy(g.dg_RmTile_Liquid_def, g.dg_RmTile_Liquid);
ds_grid_resize(g.dg_RmTile_Current, _TMX_W, _TMX_H);
ds_grid_clear(g.dg_RmTile_Current, 0);
ds_grid_copy(g.dg_RmTile_Current_def, g.dg_RmTile_Current);
ds_grid_resize(g.dg_RmTile_Spike, _TMX_W, _TMX_H);
ds_grid_clear(g.dg_RmTile_Spike, 0);
ds_grid_copy(g.dg_RmTile_Spike_def, g.dg_RmTile_Spike);
ds_grid_resize(global.dg_chain, _TMX_W, _TMX_H);
ds_grid_clear(global.dg_chain, 0);
ds_list_clear(g.dl_ceiling_bottom_rc);
with (g.burnable_mgr)
{
    ds_grid_resize(dg_RmTile_Burnable, _TMX_W, _TMX_H);
    ds_grid_clear(dg_RmTile_Burnable, 0);
    ds_grid_copy(dg_RmTile_Burnable_def, dg_RmTile_Burnable);
    ds_grid_resize(dg_Burnable, 0, ds_grid_height(dg_Burnable));
    ds_grid_clear(dg_Burnable, 0);
}
var _WallStyle01_dg = ds_grid_create(0, 0);
if (global.WallStyle01Tiles_MAIN)
{
    var _data = ds_map_find_value(f.dm_rando_dungeon_tileset, "_WallStyle01" + _TILE_FILE_NAME);
    if (!is_undefined(_data))
    {
        ds_grid_resize(_WallStyle01_dg, _TMX_W, _TMX_H);
        ds_grid_read(_WallStyle01_dg, _data);
    }
}
var _WallStyle02_dg = ds_grid_create(0, 0);
if (global.WallStyle02Tiles_MAIN)
{
    var _data = ds_map_find_value(f.dm_rando_dungeon_tileset, "_WallStyle02" + _TILE_FILE_NAME);
    if (!is_undefined(_data))
    {
        ds_grid_resize(_WallStyle02_dg, _TMX_W, _TMX_H);
        ds_grid_read(_WallStyle02_dg, _data);
    }
}
var _dl_rm_depth = ds_list_create();
var _LAYER_COUNT = ds_list_size(_dl_layer_data);
var _dl_liquid_depth, _dl_liquid_dir, _dl_liquid_yoff, _dl_liquid_speed;
if (g.mod_ANIMATE_LIQUID)
{
    _dl_liquid_depth = ds_list_create();
    _dl_liquid_speed = ds_list_create();
    _dl_liquid_dir = ds_list_create();
    _dl_liquid_yoff = ds_list_create();
}
var _dl_cloud_depth, _dl_cloud_dir, _dl_cloud_speed;
if (g.mod_CLOUD_MOVEMENT)
{
    _dl_cloud_depth = ds_list_create();
    _dl_cloud_speed = ds_list_create();
    _dl_cloud_dir = ds_list_create();
}
for (_i = 0; _i < _LAYER_COUNT; _i++)
{
    var _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
    var _layer_name = val(ds_map_find_value(_dm_layer_data, "name"), "");
    if (string_pos("tile_data_system", _layer_name))
    {
        var _pos = string_pos("v.", _layer_name) + 2;
        _data_system_ver = str_hex(string_copy(_layer_name, _pos, 2));
        break;
    }
}
var _i = ds_list_size(g.dl_TILE_DEPTHS) - 1;
while (_i >= 0)
{
    var _pi = val(ds_map_find_value(p.dm_depth_pi, hex_str(abs(ds_list_find_value(g.dl_TILE_DEPTHS, _i)))), global.PI_BGR1);
    ds_grid_set(p.dg_depth_pi, _i, 0, _pi);
    ds_grid_set(p.dg_depth_pi, _i, 1, _pi);
    ds_grid_set(p.dg_depth_pi, _i, 2, 0);
    ds_grid_set(p.dg_depth_pi, _i, 3, ds_grid_get(p.dg_depth_pi, _i, 2));
    _i--;
}
var _graphic_layer_count = 0;
for (_i = 0; _i < _LAYER_COUNT; _i++)
{
    var _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
    var _layer_name = ds_map_find_value(_dm_layer_data, "name");
    _layer_name = string(_layer_name);
    if (string_pos("BG0", _layer_name) || string_pos("FG0", _layer_name))
    {
        var _pos;
        if (string_pos("BG0", _layer_name))
        {
            _pos = string_pos("BG0", _layer_name);
        }
        else
        {
            _pos = string_pos("FG0", _layer_name);
        }
        var _name = string_copy(_layer_name, _pos, 4);
        var _depth = val(ds_map_find_value(g.dm_TILE_DEPTH, _name), -256);
        var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
        var _pi = string_copy(_layer_name, _pos + string_length(_name), 2);
        _pi = str_hex(_pi);
        _pi--;
        _pi = _pi % val(ds_map_find_value(global.dm_pi, "BGR_Count"));
        _pi = global.PI_BGR1 + _pi;
        var _permut = 1;
        _pos = string_pos(_STR_PERMUT, _layer_name);
        if (_data_system_ver < 4)
        {
            if (_pos)
            {
                _permut = str_hex(string_copy(_layer_name, _pos + string_length(_STR_PERMUT), 2));
            }
            else
            {
                _permut = 1;
            }
            _permut--;
            _permut = clamp(_permut, 0, 5);
            switch (_permut)
            {
                case 1:
                    _pi = add_pi_permut(_pi, "WBRGYKMC", _name + " permut " + "WBRGYKMC");
                    break;
                case 2:
                    _pi = add_pi_permut(_pi, "RWBGMYKC", _name + " permut " + "RWBGMYKC");
                    break;
                case 3:
                    _pi = add_pi_permut(_pi, "RBWGMKYC", _name + " permut " + "RBWGMKYC");
                    break;
                case 4:
                    _pi = add_pi_permut(_pi, "BWRGKYMC", _name + " permut " + "BWRGKYMC");
                    break;
                case 5:
                    _pi = add_pi_permut(_pi, "BRWGKMYC", _name + " permut " + "BRWGKMYC");
                    break;
            }
        }
        else if (_pos)
        {
            _pos += string_length(_STR_PERMUT);
            var _data = strR(_layer_name, _pos);
            _data = string_copy(_data, 1, min(global.COLORS_PER_PALETTE, string_length(_data)));
            _permut = "";
            _count1 = string_length(_data);
            for (var _j = 0; _j < _count1; _j++)
            {
                var _char = string_char_at(_data, _j + 1);
                if (!string_pos(_char, global.PAL_BASE_COLOR_ORDER))
                {
                }
                _permut += _char;
            }
            _pi = add_pi_permut(_pi, _permut, _name + " permut " + _permut);
        }
        ds_grid_set(p.dg_depth_pi, _idx, 0, _pi);
        ds_grid_set(p.dg_depth_pi, _idx, 1, _pi);
        ds_grid_set(p.dg_depth_pi, _idx, 2, _permut);
        ds_grid_set(p.dg_depth_pi, _idx, 3, _permut);
        if (_idx != -1)
        {
            _name = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _idx);
            ds_map_set(g.dm_tile_file, _name + "_Depth" + "_Layer" + "_Name", _layer_name);
            ds_map_set(g.dm_tile_file, _layer_name + "_Depth", _depth);
            ds_map_set(g.dm_tile_file, _layer_name + "_pal_idx", _pi);
            ds_map_set(g.dm_tile_file, _layer_name + "_pal_idx" + "_Permutation", _permut);
            _graphic_layer_count++;
        }
    }
}
if (g.ChangeRoom_timer)
{
    if (_graphic_layer_count >= 8 || (g.rm_pages_x * g.rm_pages_y) > 4)
    {
        g.ChangeRoom_timer += 8;
    }
}
if (g.dev_use_tile_markers)
{
    tile_layer_delete_(-1000);
    tile_layer_delete_(-2000);
}
_offset1 = -1;
for (_i = 0; _i < _LAYER_COUNT; _i++)
{
    var _depth = ds_list_find_value(_dl_rm_depth, _i);
    var _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
    var _dl_tile = ds_map_find_value(_dm_layer_data, "data");
    var _layer_name = ds_map_find_value(_dm_layer_data, "name");
    if (!string_pos("BG0", _layer_name) && !string_pos("FG0", _layer_name) && !string_pos("SOLIDS", _layer_name))
    {
        continue;
    }
    if (string_pos("SOLIDS", _layer_name))
    {
        _depth = -1000;
    }
    else
    {
        var _name;
        if (string_pos("BG0", _layer_name))
        {
            _name = string_copy(_layer_name, string_pos("BG0", _layer_name), 4);
        }
        else
        {
            _name = string_copy(_layer_name, string_pos("FG0", _layer_name), 4);
        }
        _depth = val(ds_map_find_value(g.dm_TILE_DEPTH, _name), -256);
    }
    var _depth_idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
    var _tile_count = ds_list_size(_dl_tile);
    for (var _j = 0; _j < _tile_count; _j++)
    {
        var _tile_data = ds_list_find_value(_dl_tile, _j);
        if (_tile_data == 0)
        {
            continue;
        }
        var _clm = _j % _TMX_W;
        var _row = _j div _TMX_W;
        if (string_pos("LIQUID_03", _layer_name))
        {
            if (string_pos("DIR_04", _layer_name))
            {
                _tile_data = (_tile_data & 1073741823) | choose(0, 1073741824, 2147483648, 3221225472);
            }
        }
        else if (g._YxY_ && !string_pos("SOLIDS", _layer_name))
        {
            if (g.rm_num & 1)
            {
                _tile_data = (_tile_data & 1073741823) | choose(0, 1073741824, 2147483648, 3221225472);
            }
            else if (g.dungeon_num && (_tile_data & 15) < 6)
            {
                _tile_data = (_tile_data & 1073741583) | (irandom(15) << 4);
            }
        }
        var _scale_x;
        if (_tile_data & 2147483648)
        {
            _scale_x = -1;
        }
        else
        {
            _scale_x = 1;
        }
        var _scale_y;
        if (_tile_data & 1073741824)
        {
            _scale_y = -1;
        }
        else
        {
            _scale_y = 1;
        }
        _tile_data--;
        _tile_data &= 1073741823;
        _tile_data = abs(_tile_data);
        var _tsrc = _tile_data & 255;
        var _ts = val(ds_map_find_value(_dm_ts_info, hex_str(_tile_data >> 8) + _STR_IDX), g.ts_TILE_MARKER);
        if (global.WallStyle01Tiles_MAIN && global.RandoDungeonTilesets_enabled && ds_grid_width(_WallStyle01_dg) && ds_grid_get(_WallStyle01_dg, _clm, _row) && !is_undefined(ds_map_find_value(global.dm_scene_wall_data, "_WallStyle01" + _TILE_FILE_NAME + _layer_name)))
        {
            var _data = ds_grid_get(_WallStyle01_dg, _clm, _row);
            _ts = ds_list_find_value(g.dl_tileset, (_data >> 8) & 255);
            _tsrc = _data & 255;
            _scale_x = 1;
            _scale_y = 1;
        }
        else if (global.WallStyle02Tiles_MAIN && global.RandoDungeonTilesets_enabled && ds_grid_width(_WallStyle02_dg) && ds_grid_get(_WallStyle02_dg, _clm, _row) && !is_undefined(ds_map_find_value(global.dm_scene_wall_data, "_WallStyle02" + _TILE_FILE_NAME + _layer_name)))
        {
            var _data = ds_grid_get(_WallStyle02_dg, _clm, _row);
            _ts = ds_list_find_value(g.dl_tileset, (_data >> 8) & 255);
            _tsrc = _data & 255;
            _scale_x = 1;
            _scale_y = 1;
        }
        else if (g.dungeon_num && string_pos("_Dungeon", background_get_name(_ts)))
        {
            if (_IS_RANDOMIZED_SCENE)
            {
                switch (_area_name1)
                {
                    case "_PalcA_":
                        _ts = 15;
                        break;
                    case "_PalcB_":
                        _ts = 16;
                        break;
                    case "_PalcC_":
                        _ts = 17;
                        break;
                    case "_PalcD_":
                        _ts = 18;
                        break;
                    case "_PalcE_":
                        _ts = 19;
                        break;
                    case "_PalcF_":
                        _ts = 20;
                        break;
                    case "_PalcG_":
                        _ts = 21;
                        break;
                }
            }
            if (global.RandoDungeonTilesets_enabled)
            {
                _ts = val(ds_map_find_value(f.dm_rando_dungeon_tileset, "_Rando_Tileset_" + background_get_name(_ts)), _ts);
            }
        }
        if (_CAN_USE_RANDOMIZED_TILES)
        {
            var _dk = background_get_name(_ts) + "_TSRC" + hex_str(_tsrc, 4);
            var _val1 = ds_map_find_value(global.dm_randomized_tiles01, _dk + "_Tileset_");
            var _val2 = ds_map_find_value(global.dm_randomized_tiles01, _dk + "_TSRC");
            if (!is_undefined(_val1) && !is_undefined(_val2))
            {
                _ts = _val1;
                _tsrc = _val2;
            }
        }
        var _x = (_clm + (_scale_x == -1)) << 3;
        var _y = (_row + (_scale_y == -1)) << 3;
        if (string_pos("SOLIDS", _layer_name))
        {
            var _clm1 = _clm;
            var _row1 = _row;
            ds_grid_set(global.dg_solid, _clm1, _row1, _tsrc);
            ds_grid_set(global.dg_solid_def, _clm1, _row1, _tsrc);
            if (g.dev_use_tile_markers && _tsrc)
            {
                tile_add(g.ts_TILE_MARKER, ((_tsrc >> 0) & 15) << 3, ((_tsrc >> 4) & 15) << 3, 8, 8, _clm1 << 3, _row1 << 3, -1000);
            }
        }
        else if (!background_exists(_ts))
        {
        }
        else
        {
            var _pos = string_pos("HIDDEN", _layer_name);
            var _hide_val;
            if (_pos)
            {
                _hide_val = str_hex(string_copy(_layer_name, _pos + _PREFIX_LEN + 1, 2));
            }
            else
            {
                _hide_val = -1;
            }
            var _tile_id = tile_add_2a(_depth, _x, _y, _ts, _tsrc, _hide_val);
            if (tile_exists(_tile_id))
            {
                tile_set_scale(_tile_id, _scale_x, _scale_y);
            }
            if (_ts == 15 || _ts == 16 || _ts == 17 || _ts == 18 || _ts == 19 || _ts == 20 || _ts == 21 || _ts == 23 || _ts == 24 || _ts == 25 || _ts == 26 || _ts == 27 || _ts == 28 || _ts == 29 || _ts == 30 || _ts == 6)
            {
                if (_tsrc == (_TSRC_A1 + 0) || _tsrc == (_TSRC_A1 + 1) || _tsrc == (_TSRC_A1 + 16) || _tsrc == (_TSRC_A1 + 17) || _tsrc == (_TSRC_B1 + 0) || _tsrc == (_TSRC_B1 + 1) || _tsrc == (_TSRC_B1 + 16) || _tsrc == (_TSRC_B1 + 17))
                {
                    _offset1 = ((_tsrc >> 4) & 1) != (_row & 1);
                    if (_clm & 2 || (_row + _offset1) & 2)
                    {
                        if (_tsrc < _TSRC_B1)
                        {
                            _tsrc += 2;
                        }
                        else
                        {
                            _tsrc += 36;
                        }
                    }
                }
                else if ((_tsrc >= 48 && _tsrc <= 55) || (_tsrc >= 82 && _tsrc <= 83))
                {
                    ds_list_add(g.dl_ceiling_bottom_rc, _tile_id);
                }
            }
            if (_has_drop_spawner)
            {
                var _dk = "_Drop_Spawner" + g.rm_name;
                if (is_undefined(ds_map_find_value(global.DropSpawner_dm, _dk + "_Tileset_")))
                {
                    if (_ts == 8)
                    {
                        if (((_tsrc >> 4) & 15) >= 0 && ((_tsrc >> 4) & 15) <= 4 && (_tsrc & 15) >= 0 && (_tsrc & 15) <= 3)
                        {
                            ds_map_set(global.DropSpawner_dm, _dk + "_Tileset_", _ts);
                            if ((_tsrc & 15) >= 2)
                            {
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "A", (_tsrc & 240) | 2);
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "9", (_tsrc & 240) | 3);
                            }
                            else
                            {
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "A", (_tsrc & 240) | 0);
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "9", (_tsrc & 240) | 1);
                            }
                            ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "6", (_tsrc & 240) | 4);
                            ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "5", (_tsrc & 240) | 5);
                        }
                    }
                    else if (_ts == 6 || _ts == 15 || _ts == 16 || _ts == 17 || _ts == 18 || _ts == 19 || _ts == 20 || _ts == 21 || _ts == 23 || _ts == 24 || _ts == 25 || _ts == 26 || _ts == 27 || _ts == 28 || _ts == 29 || _ts == 30)
                    {
                        if (_tsrc == 224 || _tsrc == 225 || _tsrc == 226 || _tsrc == 227)
                        {
                            ds_map_set(global.DropSpawner_dm, _dk + "_Tileset_", _ts);
                            if (_tsrc == 226 || _tsrc == 227)
                            {
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "A", 226);
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "9", 227);
                            }
                            else
                            {
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "A", 224);
                                ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "9", 225);
                            }
                            ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "6", 240);
                            ds_map_set(global.DropSpawner_dm, _dk + "_TSRC" + "5", 241);
                        }
                    }
                }
            }
            _pos = string_pos("VISIBLE", _layer_name);
            if (_pos)
            {
                _val = string_copy(_layer_name, _pos + string_length("VISIBLE") + 1, 2);
                _val = str_hex(_val) != 0;
                if (!_val)
                {
                    tile_layer_hide(_depth);
                }
            }
            var _val = 0;
            _pos = string_pos("SPIKE", _layer_name);
            if (_pos)
            {
                var _type = string_copy(_layer_name, _pos + string_length("SPIKE"), 2);
                switch (_type)
                {
                    case "01":
                        _val = 208;
                        break;
                    case "02":
                        _val = 209;
                        break;
                }
                if (_val)
                {
                    if (!ds_grid_width(g.dg_RmTile_Spike))
                    {
                        ds_grid_resize(g.dg_RmTile_Spike, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Spike, 0);
                        ds_grid_resize(g.dg_RmTile_Spike_def, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Spike_def, 0);
                    }
                    var _clm1 = _clm;
                    var _row1 = _row;
                    ds_grid_set(dg_RmTile_Spike, _clm1, _row1, (_depth_idx << 8) | _val);
                    ds_grid_set(dg_RmTile_Spike_def, _clm1, _row1, ds_grid_get(dg_RmTile_Spike, _clm1, _row1));
                    if (g.dev_use_tile_markers)
                    {
                        tile_add(g.ts_TILE_MARKER, ((_val >> 0) & 15) << 3, ((_val >> 4) & 15) << 3, 8, 8, _clm1 << 3, _row1 << 3, -2000);
                    }
                }
            }
            _val = 0;
            _pos = string_pos("CHAIN", _layer_name);
            if (_pos)
            {
                var _type = string_copy(_layer_name, _pos + string_length("CHAIN"), 2);
                switch (_type)
                {
                    case "01":
                        _val = 224;
                        break;
                    case "02":
                        _val = 225;
                        break;
                }
                if (_val)
                {
                    if (!ds_grid_width(global.dg_chain))
                    {
                        ds_grid_resize(global.dg_chain, _TMX_W, _TMX_H);
                        ds_grid_clear(global.dg_chain, 0);
                    }
                    var _clm1 = _clm;
                    var _row1 = _row;
                    ds_grid_set(global.dg_chain, _clm1, _row1, (_depth_idx << 8) | _val);
                }
            }
            _val = 0;
            _pos = string_pos("BURNABLE", _layer_name);
            if (_pos)
            {
                var _type = string_copy(_layer_name, _pos + string_length("BURNABLE") + 1, 2);
                if (_type == "01" || _type == "02")
                {
                    _rm_has_burnables = 1;
                    _Burnable_pi = val(ds_map_find_value(g.dm_tile_file, _layer_name + "_pal_idx"), _Burnable_pi);
                    with (g.burnable_mgr)
                    {
                        if (_tsrc == 80 || _tsrc == 81 || _tsrc == 82 || _tsrc == 83 || _tsrc == 152 || _tsrc == 153 || _tsrc == 168 || _tsrc == 169 || _tsrc == 177)
                        {
                            _val = 1;
                        }
                        else
                        {
                            _val = 3;
                        }
                        if (!ds_grid_width(dg_RmTile_Burnable))
                        {
                            ds_grid_resize(dg_RmTile_Burnable, _TMX_W, _TMX_H);
                            ds_grid_clear(dg_RmTile_Burnable, 0);
                            ds_grid_resize(dg_RmTile_Burnable_def, _TMX_W, _TMX_H);
                            ds_grid_clear(dg_RmTile_Burnable_def, 0);
                        }
                        ds_grid_set(dg_RmTile_Burnable, _clm, _row, (_depth_idx << 8) | _val);
                        ds_grid_set(dg_RmTile_Burnable_def, _clm, _row, ds_grid_get(dg_RmTile_Burnable, _clm, _row));
                    }
                }
            }
            _val = 0;
            _pos = string_pos("CURRENT", _layer_name);
            if (_pos)
            {
                var _type = string_copy(_layer_name, _pos + string_length("CURRENT") + 1, 2);
                switch (_type)
                {
                    case "01":
                        _val = 240;
                        break;
                    case "02":
                        _val = 241;
                        break;
                }
                if (_val)
                {
                    if (!ds_grid_width(g.dg_RmTile_Current))
                    {
                        ds_grid_resize(g.dg_RmTile_Current, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Current, 0);
                        ds_grid_resize(g.dg_RmTile_Current_def, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Current_def, 0);
                    }
                    ds_grid_set(g.dg_RmTile_Current, _clm, _row, (_depth_idx << 8) | _val);
                    ds_grid_set(g.dg_RmTile_Current_def, _clm, _row, ds_grid_get(g.dg_RmTile_Current, _clm, _row));
                }
            }
            _val = 0;
            _pos = string_pos("BREAK_", _layer_name);
            if (_pos && !_val)
            {
                var _type = string_copy(_layer_name, _pos + _PREFIX_LEN + 1, 2);
                switch (_type)
                {
                    case "01":
                        _val = 160;
                        break;
                    case "02":
                        _val = 163;
                        break;
                    case "03":
                        _val = 168;
                        break;
                    case "04":
                        _val = 171;
                        break;
                }
                if (_val)
                {
                    if (!ds_grid_width(g.dg_RmTile_Break))
                    {
                        ds_grid_resize(g.dg_RmTile_Break, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Break, 0);
                        ds_grid_resize(g.dg_RmTile_Break_def, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Break_def, 0);
                    }
                    var _clm1 = _clm;
                    var _row1 = _row;
                    ds_grid_set(g.dg_RmTile_Break, _clm1, _row1, (_depth_idx << 8) | _val);
                    ds_grid_set(g.dg_RmTile_Break_def, _clm1, _row1, ds_grid_get(g.dg_RmTile_Break, _clm1, _row1));
                    if (g.dev_use_tile_markers)
                    {
                        tile_add(g.ts_TILE_MARKER, ((_val >> 0) & 15) << 3, ((_val >> 4) & 15) << 3, 8, 8, _clm1 << 3, _row1 << 3, -2000);
                    }
                }
            }
            _pos = string_pos("LIQUID", _layer_name);
            if (_pos && !_val)
            {
                var _type = string_copy(_layer_name, _pos + _PREFIX_LEN + 1, 2);
                switch (_type)
                {
                    case "01":
                        _val = 172;
                        break;
                    case "02":
                        _val = 173;
                        break;
                    case "03":
                        _val = 174;
                        break;
                }
                if (_val)
                {
                    if (!ds_grid_width(g.dg_RmTile_Liquid))
                    {
                        ds_grid_resize(g.dg_RmTile_Liquid, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Liquid, 0);
                        ds_grid_resize(g.dg_RmTile_Liquid_def, _TMX_W, _TMX_H);
                        ds_grid_clear(g.dg_RmTile_Liquid_def, 0);
                    }
                    var _clm1 = _clm;
                    var _row1 = _row;
                    ds_grid_set(g.dg_RmTile_Liquid, _clm1, _row1, (_depth_idx << 8) | _val);
                    ds_grid_set(g.dg_RmTile_Liquid_def, _clm1, _row1, ds_grid_get(g.dg_RmTile_Liquid, _clm1, _row1));
                    if (g.dev_use_tile_markers)
                    {
                        tile_add(g.ts_TILE_MARKER, ((_val >> 0) & 15) << 3, ((_val >> 4) & 15) << 3, 8, 8, _clm1 << 3, _row1 << 3, -2000);
                    }
                }
            }
            _pos = string_pos("CLOUDS", _layer_name);
            if (_pos && !_val)
            {
                var _type = string_copy(_layer_name, _pos + _PREFIX_LEN + 1, 2);
                switch (_type)
                {
                    case "01":
                        _val = 192;
                        break;
                }
            }
            if (g.mod_ANIMATE_LIQUID)
            {
                if (_val == 172 || _val == 173 || _val == 174)
                {
                    var _idx = ds_list_find_index(_dl_liquid_depth, _depth);
                    if (_idx + 1 || string_pos(_STR_SPEED_, _layer_name))
                    {
                        if (!(_idx + 1))
                        {
                            _pos = string_pos(_STR_DIR_, _layer_name);
                            var _dir;
                            if (_pos)
                            {
                                _dir = str_hex(string_copy(_layer_name, _pos + string_length(_STR_DIR_), 2));
                            }
                            else
                            {
                                _dir = 1;
                            }
                            _dir &= 15;
                            if ((_dir & 3) == 3)
                            {
                                _dir = (_dir & 12) | 1;
                            }
                            if ((_dir & 12) == 12)
                            {
                                _dir = (_dir & 3) | 4;
                            }
                            ds_list_add(_dl_liquid_dir, _dir);
                            var _val2;
                            if (_val == 172 && !(_dir & 12))
                            {
                                _val2 = 1;
                            }
                            else
                            {
                                _val2 = 0;
                            }
                            ds_list_add(_dl_liquid_yoff, _val2);
                            _pos = string_pos(_STR_SPEED_, _layer_name);
                            _pos += string_length(_STR_SPEED_);
                            ds_list_add(_dl_liquid_speed, str_hex(string_copy(_layer_name, _pos, 2)));
                            ds_list_add(_dl_liquid_depth, _depth);
                            _idx = ds_list_size(_dl_liquid_depth) - 1;
                        }
                        if (tile_exists(_tile_id))
                        {
                            var _dir = bit_dir(ds_list_find_value(_dl_liquid_dir, _idx));
                            _clm = tile_get_x(_tile_id) >> 3;
                            if ((_dir && !_clm) || (!_dir && _clm == (_TMX_W - 1)))
                            {
                                if (_dir)
                                {
                                    _x = -8;
                                }
                                else
                                {
                                    _x = _TMX_W << 3;
                                }
                                _y = tile_get_y(_tile_id);
                                tile_add(tile_get_background(_tile_id), tile_get_left(_tile_id), tile_get_top(_tile_id), 8, 8, _x, _y, _depth);
                            }
                        }
                    }
                }
            }
            if (g.mod_CLOUD_MOVEMENT && _val == 192)
            {
                var _idx = ds_list_find_index(_dl_cloud_depth, _depth);
                if (_idx + 1 || string_pos(_STR_SPEED_, _layer_name))
                {
                    if (!(_idx + 1))
                    {
                        _pos = string_pos(_STR_DIR_, _layer_name);
                        if (_pos)
                        {
                            _val = str_hex(string_copy(_layer_name, _pos + string_length(_STR_DIR_), 2));
                        }
                        else
                        {
                            _val = 1;
                        }
                        _val &= 15;
                        if ((_val & 3) == 3)
                        {
                            _val = (_val & 12) | 1;
                        }
                        if ((_val & 12) == 12)
                        {
                            _val = (_val & 3) | 4;
                        }
                        ds_list_add(_dl_cloud_dir, _val);
                        _pos = string_pos(_STR_SPEED_, _layer_name);
                        _pos += string_length(_STR_SPEED_);
                        ds_list_add(_dl_cloud_speed, str_hex(string_copy(_layer_name, _pos, 2)));
                        ds_list_add(_dl_cloud_depth, _depth);
                        _idx = ds_list_size(_dl_cloud_depth) - 1;
                    }
                }
            }
        }
    }
}
if (_rm_has_burnables)
{
    with (g.burnable_mgr)
    {
        scene_has_burnable = _rm_has_burnables;
        Burnable_pi = _Burnable_pi;
        var _clms = ds_grid_width(dg_RmTile_Burnable);
        var _rows = ds_grid_height(dg_RmTile_Burnable);
        _i = (_clms * _rows) - 1;
        while (_i >= 0)
        {
            var _clm1 = _i % _clms;
            var _row1 = _i div _clms;
            var _val = ds_grid_get(dg_RmTile_Burnable, _clm1, _row1);
            if ((_val & 255) == 1)
            {
                if (!ds_grid_get(global.dg_solid, _clm1, _row1))
                {
                    ds_grid_set(global.dg_solid, _clm1, _row1, 1);
                    ds_grid_set(global.dg_solid_def, _clm1, _row1, 1);
                    if (g.dev_use_tile_markers)
                    {
                        tile_add(g.ts_TILE_MARKER, 8, 0, 8, 8, _clm1 << 3, _row1 << 3, -1000);
                    }
                }
                else
                {
                    ds_grid_set(dg_RmTile_Burnable, _clm1, _row1, (_val & 65280) | 2);
                    ds_grid_set(dg_RmTile_Burnable_def, _clm1, _row1, ds_grid_get(dg_RmTile_Burnable, _clm1, _row1));
                }
            }
            _i--;
        }
    }
}
if (g.dev_use_tile_markers)
{
    tile_layer_hide(-1000);
    tile_layer_hide(-2000);
}
if (g.mod_ANIMATE_LIQUID)
{
    _count = ds_list_size(_dl_liquid_depth);
    ds_grid_resize(g.dg_anim_liquid, _count, 7);
    ds_grid_clear(g.dg_anim_liquid, 0);
    for (_i = 0; _i < _count; _i++)
    {
        ds_grid_set(g.dg_anim_liquid, _i, 0, ds_list_find_value(_dl_liquid_depth, _i));
        ds_grid_set(g.dg_anim_liquid, _i, 1, max(0, bit1st(ds_list_find_value(_dl_liquid_speed, _i)) - 1));
        ds_grid_set(g.dg_anim_liquid, _i, 2, ds_list_find_value(_dl_liquid_dir, _i));
        ds_grid_set(g.dg_anim_liquid, _i, 3, 0);
        ds_grid_set(g.dg_anim_liquid, _i, 4, 0);
        ds_grid_set(g.dg_anim_liquid, _i, 5, 0);
        ds_grid_set(g.dg_anim_liquid, _i, 6, 0);
        var _val = ds_list_find_value(_dl_liquid_yoff, _i);
        ds_grid_set(g.dg_anim_liquid, _i, 6, _val);
        if (_val != 0)
        {
            tile_layer_shift(ds_grid_get(g.dg_anim_liquid, _i, 0), 0, _val);
        }
    }
    ds_list_destroy(_dl_liquid_depth);
    _dl_liquid_depth = undefined;
    ds_list_destroy(_dl_liquid_speed);
    _dl_liquid_speed = undefined;
    ds_list_destroy(_dl_liquid_dir);
    _dl_liquid_dir = undefined;
    ds_list_destroy(_dl_liquid_yoff);
    _dl_liquid_yoff = undefined;
}
if (g.mod_CLOUD_MOVEMENT)
{
    _count = ds_list_size(_dl_cloud_depth);
    ds_grid_resize(g.dg_anim_clouds, _count, 5);
    ds_grid_clear(g.dg_anim_clouds, 0);
    for (_i = 0; _i < _count; _i++)
    {
        ds_grid_set(g.dg_anim_clouds, _i, 0, ds_list_find_value(_dl_cloud_depth, _i));
        ds_grid_set(g.dg_anim_clouds, _i, 1, max(0, bit1st(ds_list_find_value(_dl_cloud_speed, _i)) - 1));
        ds_grid_set(g.dg_anim_clouds, _i, 2, ds_list_find_value(_dl_cloud_dir, _i));
        ds_grid_set(g.dg_anim_clouds, _i, 3, 0);
        ds_grid_set(g.dg_anim_clouds, _i, 4, 0);
    }
    ds_list_destroy(_dl_cloud_depth);
    _dl_cloud_depth = undefined;
    ds_list_destroy(_dl_cloud_speed);
    _dl_cloud_speed = undefined;
    ds_list_destroy(_dl_cloud_dir);
    _dl_cloud_dir = undefined;
}
ds_list_destroy(_dl_rm_depth);
_dl_rm_depth = undefined;
if (_dm_ts_info != -1)
{
    ds_map_destroy(_dm_ts_info);
}
_dm_ts_info = undefined;
_i = ds_grid_width(g.dg_tile_anim) - 1;
while (_i >= 0)
{
    var _anim_num = ds_grid_get(g.dg_tile_anim, _i, 0);
    var _dk = "_Anim" + hex_str(_anim_num);
    var _seq = ds_map_find_value(g.dm_tile, _dk + "_Sequence");
    var _loop = ds_map_find_value(g.dm_tile, _dk + "_Anim" + "_Loop");
    ds_grid_set(g.dg_tile_anim, _i, 1, 0);
    ds_grid_set(g.dg_tile_anim, _i, 2, _seq);
    ds_grid_set(g.dg_tile_anim, _i, 3, 0);
    ds_grid_set(g.dg_tile_anim, _i, 4, _loop);
    ds_grid_set(g.dg_tile_anim, _i, 5, 0);
    ds_grid_set(g.dg_tile_anim, _i, 6, 0);
    ds_grid_set(g.dg_tile_anim, _i, 7, 1);
    ds_grid_set(g.dg_tile_anim, _i, 8, 0);
    _i--;
}
ds_grid_destroy(_WallStyle01_dg);
_WallStyle01_dg = undefined;
ds_grid_destroy(_WallStyle02_dg);
_WallStyle02_dg = undefined;
show_debug_message("scene_enter_add_tiles() END. " + string(current_time - _START_TIME));
show_debug_message("");
