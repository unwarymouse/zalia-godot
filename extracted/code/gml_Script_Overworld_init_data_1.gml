show_debug_message("Overworld_init_data_1()");
var _C0 = isVal(OVERWORLD_INIT_METHOD, 2);
var _C1 = isVal(OVERWORLD_INIT_METHOD, 3);
var _C2 = _C0 || _C1;
if (_C1)
{
    var _SCR_NAME = "Overworld_init_data_2()";
    var _FILE_NAME1 = "ow_tile_data/OverworldData01.txt";
    repeat (16)
    {
        sdm("");
    }
    sdm("// ------- AUTOMATED CODE FOR OVERWORLD INIT DATA STARTS HERE -------");
    sdm("var _data;");
    repeat (2)
    {
        sdm("");
    }
    sdm("dm_file_data = -1;");
    repeat (1)
    {
        sdm("");
    }
    sdm("var             _FILE_NAME1 = '" + _FILE_NAME1 + "';");
    sdm("if (file_exists(_FILE_NAME1))");
    sdm("{");
    sdm("    var _FILE      = file_text_open_read(working_directory+_FILE_NAME1);");
    sdm("    var _FILE_DATA = file_text_read_string(_FILE);");
    sdm("                     file_text_close(      _FILE);");
    sdm("    dm_file_data = json_decode(_FILE_DATA);");
    sdm("}");
    sdm("else");
    sdm("{");
    sdm("    show_debug_message('');");
    sdm("    show_debug_message('!!!! WARNING! " + _SCR_NAME + ". File  `" + _FILE_NAME1 + "`  does not exist !!!!');");
    sdm("    show_debug_message('');");
    sdm("    exit; // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    sdm("}");
    repeat (2)
    {
        sdm("");
    }
    sdm("if (dm_file_data==-1)");
    sdm("{");
    sdm("    show_debug_message('');");
    sdm("    show_debug_message('!!!! WARNING! " + _SCR_NAME + ". `dm_file_data = json_decode(_FILE_DATA);` failed to get data !!!!');");
    sdm("    show_debug_message('');");
    sdm("    exit; // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    sdm("}");
    repeat (2)
    {
        sdm("");
    }
    sdm("_data = dm_file_data[?dk_Map0];");
    sdm("if (is_undefined(_data))");
    sdm("{");
    sdm("    show_debug_message('');");
    sdm("    show_debug_message('!!!! WARNING! " + _SCR_NAME + ". `dm_file_data[?dk_Map0]` is undefined !!!!');");
    sdm("    show_debug_message('');");
    sdm("    exit; // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    sdm("}");
    repeat (2)
    {
        sdm("");
    }
    sdm("dm = json_decode(_data);");
    sdm("if (dm==-1)");
    sdm("{");
    sdm("    show_debug_message('');");
    sdm("    show_debug_message('!!!! WARNING! " + _SCR_NAME + ". `dm = json_decode(_data);` failed to get data !!!!');");
    sdm("    show_debug_message('');");
    sdm("    exit; // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
    sdm("}");
}
if (_C2)
{
    repeat (8)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("var _i,_j, _idx, _val1,_val2, _count1,_count2;");
}
if (_C0)
{
    sdm("var _clms,_rows;");
}
if (_C0)
{
    sdm("var _owrc,_owrc_, _ow_clm,_ow_row, _ow_clm_,_ow_row_;");
}
if (_C1)
{
    sdm("var _owrc,_owrc_;");
}
var _tsrc0 = 0;
if (_C0)
{
    sdm("var _tsrc;");
}
if (_C0)
{
    sdm("var _dk, _str1,_str2, _data;");
}
if (_C2)
{
    sdm("var _scene_id;");
}
if (_C0)
{
    sdm("var _dl1 = ds_list_create();");
}
var _owrc_printed = 0;
var _tsrc_started = 0;
var _solid_started = 0;
var _dg_AreaNames_started = 0;
var _dg_hidden_exits_help_started = 0;
var _dg_ChangeTiles_Boots_started = 0;
var _sceneowrc_started = 0;
var _encounterareas_started = 0;
var _exits_started = 0;
var _dg_boulders_started = 0;
var _RiverDevil_started = 0;
var _flute_started = 0;
var _raft_started = 0;
var _values_were_set = 0;
var _dl1 = ds_list_create();
var _dl2 = ds_list_create();
var _dg_tsrcub = ds_grid_create(0, 2);
var _db_str = "";
var _dm_Tiled_file_data = -1;
var _file_name = "ow_tile_data/OvrwA_00.json";
if (file_exists(_file_name))
{
    var _file_data = "";
    var _file = file_text_open_read(working_directory + _file_name);
    while (!file_text_eof(_file))
    {
        _file_data += file_text_readln(_file);
    }
    file_text_close(_file);
    _dm_Tiled_file_data = json_decode(_file_data);
}
if (_dm_Tiled_file_data == -1)
{
    repeat (2)
    {
        show_debug_message("");
    }
    show_debug_message("!!!! WARNING! Overworld_init_data_1(). `_dm_Tiled_file_data` failed to get data from '" + _file_name + "' !!!!");
    repeat (2)
    {
        show_debug_message("");
    }
    exit;
}
var _TMX_W = ds_map_find_value(_dm_Tiled_file_data, "width");
var _TMX_H = ds_map_find_value(_dm_Tiled_file_data, "height");
var _TMX_TILE_W = ds_map_find_value(_dm_Tiled_file_data, "tilewidth");
var _TMX_TILE_H = ds_map_find_value(_dm_Tiled_file_data, "tileheight");
var _STR_IDX = "_idx";
var _STR_NAME = "_name";
var _dm_ts_info = ds_map_create();
var _dl_ts_data = ds_map_find_value(_dm_Tiled_file_data, "tilesets");
var _dg_ts_data = ds_grid_create(0, 5);
var _list_idx_of_ts = 0;
var _AccessOw_len = 0;
var _dm_prop_value = ds_map_create();
var _dl_layer_data = ds_map_find_value(_dm_Tiled_file_data, "layers");
var _count_j = 0;
var _str_j = "";
var _STR_ENC = "ENC";
var _STR_AREA = "AREA";
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
    sdm("var         _dl_AreaNames = ds_list_create();");
    sdm("ds_list_add(_dl_AreaNames,'NORTH CASTLE FIELD');");
    sdm("ds_list_add(_dl_AreaNames,'NORTH CASTLE WOODS'); // 18 character limit");
    sdm("ds_list_add(_dl_AreaNames,'NORTH CASTLE LAKE');");
    sdm("ds_list_add(_dl_AreaNames,'RAURU WOODS');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'TANTARI DESERT');");
    sdm("ds_list_add(_dl_AreaNames,'PARAPA DESERT');");
    sdm("ds_list_add(_dl_AreaNames,'RUTO MOUNTAINS');");
    sdm("ds_list_add(_dl_AreaNames,'SARIA FIELD');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'SARIA WOODS');");
    sdm("ds_list_add(_dl_AreaNames,'SARIA BAY');");
    sdm("ds_list_add(_dl_AreaNames,'SARIA CEMETERY');");
    sdm("ds_list_add(_dl_AreaNames,'MORUGE SWAMP');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'MIDORO FIELD');");
    sdm("ds_list_add(_dl_AreaNames,'MIDORO SWAMP');");
    sdm("ds_list_add(_dl_AreaNames,'ROYAL CEMETERY');");
    sdm("ds_list_add(_dl_AreaNames,'DEATH MOUNTAIN');");
    sdm("//                                                      //");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'NABOORU FIELD');");
    sdm("ds_list_add(_dl_AreaNames,'NABOORU BAY');");
    sdm("ds_list_add(_dl_AreaNames,'DARUNIA FIELD');");
    sdm("ds_list_add(_dl_AreaNames,'DARUNIA FOREST');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'DARUNIA MOUNTAINS');");
    sdm("ds_list_add(_dl_AreaNames,'KASUTO CEMETERY');");
    sdm("ds_list_add(_dl_AreaNames,'KASUTO FOREST');");
    sdm("ds_list_add(_dl_AreaNames,'KASUTO SWAMP');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'SEASHORE');");
    sdm("ds_list_add(_dl_AreaNames,'VALLEY OF DEATH');");
    sdm("ds_list_add(_dl_AreaNames,'MAZE ISLAND');");
    sdm("ds_list_add(_dl_AreaNames,'WHALE ISLAND');");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'SARIA RIVER');");
    sdm("ds_list_add(_dl_AreaNames,'NABOORU WOODS');");
    sdm("ds_list_add(_dl_AreaNames,'MAKARRHA');");
    sdm("ds_list_add(_dl_AreaNames,'DRAGMIRE'); // DRAGMIRE A");
    sdm("//                                                      //");
    sdm("ds_list_add(_dl_AreaNames,'DRAGMIRE'); // DRAGMIRE B (Island behind Dragmire)");
}
var _dl_AreaNames = ds_list_create();
ds_list_add(_dl_AreaNames, "NORTH CASTLE FIELD");
ds_list_add(_dl_AreaNames, "NORTH CASTLE WOODS");
ds_list_add(_dl_AreaNames, "NORTH CASTLE LAKE");
ds_list_add(_dl_AreaNames, "RAURU WOODS");
ds_list_add(_dl_AreaNames, "TANTARI DESERT");
ds_list_add(_dl_AreaNames, "PARAPA DESERT");
ds_list_add(_dl_AreaNames, "RUTO MOUNTAINS");
ds_list_add(_dl_AreaNames, "SARIA FIELD");
ds_list_add(_dl_AreaNames, "SARIA WOODS");
ds_list_add(_dl_AreaNames, "SARIA BAY");
ds_list_add(_dl_AreaNames, "SARIA CEMETERY");
ds_list_add(_dl_AreaNames, "MORUGE SWAMP");
ds_list_add(_dl_AreaNames, "MIDORO FIELD");
ds_list_add(_dl_AreaNames, "MIDORO SWAMP");
ds_list_add(_dl_AreaNames, "ROYAL CEMETERY");
ds_list_add(_dl_AreaNames, "DEATH MOUNTAIN");
ds_list_add(_dl_AreaNames, "NABOORU FIELD");
ds_list_add(_dl_AreaNames, "NABOORU BAY");
ds_list_add(_dl_AreaNames, "DARUNIA FIELD");
ds_list_add(_dl_AreaNames, "DARUNIA FOREST");
ds_list_add(_dl_AreaNames, "DARUNIA MOUNTAINS");
ds_list_add(_dl_AreaNames, "KASUTO CEMETERY");
ds_list_add(_dl_AreaNames, "KASUTO FOREST");
ds_list_add(_dl_AreaNames, "KASUTO SWAMP");
ds_list_add(_dl_AreaNames, "SEASHORE");
ds_list_add(_dl_AreaNames, "VALLEY OF DEATH");
ds_list_add(_dl_AreaNames, "MAZE ISLAND");
ds_list_add(_dl_AreaNames, "WHALE ISLAND");
ds_list_add(_dl_AreaNames, "SARIA RIVER");
ds_list_add(_dl_AreaNames, "NABOORU WOODS");
ds_list_add(_dl_AreaNames, "MAKARRHA");
ds_list_add(_dl_AreaNames, "DRAGMIRE");
ds_list_add(_dl_AreaNames, "DRAGMIRE");
ds_list_add(_dl_AreaNames, "???");
if (_C2)
{
    repeat (4)
    {
        sdm("");
    }
}
OW_CLMS = ds_map_find_value(_dm_Tiled_file_data, "width");
if (_C2)
{
    sdm("OW_CLMS = $" + hex_str(OW_CLMS) + ";");
}
OW_ROWS = ds_map_find_value(_dm_Tiled_file_data, "height");
if (_C2)
{
    sdm("OW_ROWS = $" + hex_str(OW_ROWS) + ";");
}
OW_W = OW_CLMS << SHIFT;
if (_C2)
{
    sdm("OW_W = OW_CLMS<<SHIFT;");
}
OW_H = OW_ROWS << SHIFT;
if (_C2)
{
    sdm("OW_H = OW_ROWS<<SHIFT;");
}
var _str = "";
var _count = ds_list_size(_dl_ts_data);
var _dm_ts_data;
for (var _i = 0; _i < _count; _i++)
{
    var _name = "";
    _dm_ts_data = ds_list_find_value(_dl_ts_data, _i);
    _str = ds_map_find_value(_dm_ts_data, "source");
    var _j = string_length(_str);
    while (_j >= 1)
    {
        if (string_char_at(_str, _j) != "/")
        {
        }
        else
        {
            _name = string_copy(_str, _j + 1, string_length(_str) - _j - 4);
            var _ts = val(ds_map_find_value(g.dm_tileset, _name));
            if (!_ts)
            {
                _ts = TILESET1;
                _name = background_get_name(_ts);
            }
            ds_map_set(_dm_ts_info, hex_str(_i) + _STR_NAME, _name);
            ds_map_set(_dm_ts_info, hex_str(_i) + _STR_IDX, _ts);
            var _idx = ds_grid_width(_dg_ts_data);
            ds_grid_resize(_dg_ts_data, _idx + 1, ds_grid_height(_dg_ts_data));
            ds_grid_set(_dg_ts_data, _idx, 0, _ts);
            ds_grid_set(_dg_ts_data, _idx, 1, _name);
            ds_grid_set(_dg_ts_data, _idx, 2, ds_map_find_value(_dm_ts_data, "firstgid"));
            var _tile_w = val(ds_map_find_value(g.dm_tileset, _name + "_Tile" + "_Width"), T_SIZE);
            var _tile_h = val(ds_map_find_value(g.dm_tileset, _name + "_Tile" + "_Height"), T_SIZE);
            ds_grid_set(_dg_ts_data, _idx, 3, ds_grid_get(_dg_ts_data, _idx, 2) + (val(ds_map_find_value(g.dm_tileset, _name + "_Tile" + "_Count"), 256) - 1));
            ds_grid_set(_dg_ts_data, _idx, 4, ds_list_find_index(g.dl_tileset, _ts));
            break;
        }
        _j--;
    }
    ds_map_clear(_dm_ts_data);
}
var _dg_ts_data_W = ds_grid_width(_dg_ts_data);
if (_C2)
{
    repeat (2)
    {
        sdm("");
    }
}
ds_grid_resize(dg_tsrc_def, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_tsrc_def, TSRC_WATER01);
ds_grid_copy(dg_tsrc, dg_tsrc_def);
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("ds_grid_resize(dg_tsrc_def, OW_CLMS, OW_ROWS);");
}
if (_C0)
{
    sdm("ds_grid_clear( dg_tsrc_def, TSRC_WATER01);");
}
if (_C0)
{
    sdm("ds_grid_copy(  dg_tsrc,dg_tsrc_def);");
}
ds_grid_resize(dg_solid_def, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_solid_def, 0);
ds_grid_copy(dg_solid, dg_solid_def);
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("ds_grid_resize(dg_solid_def, OW_CLMS, OW_ROWS);");
}
if (_C0)
{
    sdm("ds_grid_clear( dg_solid_def, 0);");
}
if (_C0)
{
    sdm("ds_grid_copy(  dg_solid,dg_solid_def);");
}
ds_grid_resize(dg_area, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_area, -1);
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("ds_grid_resize(dg_area, OW_CLMS, OW_ROWS);");
}
if (_C0)
{
    sdm("ds_grid_clear( dg_area, -1);");
}
ds_grid_resize(dg_AreaNames, OW_CLMS, OW_ROWS);
ds_grid_clear(dg_AreaNames, "???");
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("ds_grid_resize(dg_AreaNames, OW_CLMS, OW_ROWS);");
}
if (_C0)
{
    sdm("ds_grid_clear( dg_AreaNames, MapAreaName_DEF);");
}
ds_grid_resize(HiddenExitIndicator_dg, 0, ds_grid_height(HiddenExitIndicator_dg));
ds_grid_clear(HiddenExitIndicator_dg, 0);
if (_C0)
{
    repeat (1)
    {
        sdm("");
    }
}
if (_C0)
{
    sdm("ds_grid_resize(HiddenExitIndicator_dg, 0,ds_grid_height(HiddenExitIndicator_dg));");
}
if (_C0)
{
    sdm("ds_grid_clear (HiddenExitIndicator_dg, 0);");
}
var _layer_count = ds_list_size(_dl_layer_data);
var _dl_data, _dm_layer_data, _dl_prop_data, _dm_prop_data, _dm_obj_data;
for (var _i = 0; _i < _layer_count; _i++)
{
    _values_were_set = 0;
    _owrc_printed = 0;
    _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
    var _layer_name = ds_map_find_value(_dm_layer_data, "name");
    var _layer_type = ds_map_find_value(_dm_layer_data, "type");
    if (_layer_type == "tilelayer")
    {
        _dl_data = ds_map_find_value(_dm_layer_data, "data");
    }
    else if (_layer_type == "objectgroup")
    {
        _dl_data = ds_map_find_value(_dm_layer_data, "objects");
    }
    _count_j = ds_list_size(_dl_data);
    for (var _j = 0; _j < _count_j; _j++)
    {
        _owrc_printed = 0;
        _list_idx_of_ts = 0;
        _str_j = hex_str(_j);
        if (_layer_type == "objectgroup")
        {
            _dm_obj_data = ds_list_find_value(_dl_data, _j);
        }
        var _ow_clm, _ow_row;
        if (_layer_type == "tilelayer")
        {
            _ow_clm = _j % OW_CLMS;
            _ow_row = _j div OW_CLMS;
        }
        else if (_layer_type == "objectgroup")
        {
            _ow_clm = ds_map_find_value(_dm_obj_data, "x") >> SHIFT;
            _ow_row = ds_map_find_value(_dm_obj_data, "y") >> SHIFT;
            if (!is_undefined(ds_map_find_value(_dm_obj_data, "gid")))
            {
                _ow_row--;
            }
        }
        else
        {
            _ow_clm = 0;
            _ow_row = 0;
        }
        var _ow_clm_ = hex_str(_ow_clm);
        var _ow_row_ = hex_str(_ow_row);
        var _owrc = (_ow_row << 8) | _ow_clm;
        var _owrc_ = hex_str(_owrc, 4);
        if (string_pos(_STR_AREA, _layer_name) && !string_pos("AREA_NAMES", _layer_name))
        {
            var _area = string_copy(_layer_name, string_length(_STR_AREA) + 1, string_length("_WestA_"));
            var _idx = ds_list_find_index(g.dl_AREA_NAME, _area);
            if (_idx + 1)
            {
                var _clms = ds_map_find_value(_dm_obj_data, "width") >> SHIFT;
                var _rows = ds_map_find_value(_dm_obj_data, "height") >> SHIFT;
                _str = string_copy(_layer_name, string_length(_layer_name) - 1, 2);
                if (_C0)
                {
                    if (!_encounterareas_started)
                    {
                        repeat (4)
                        {
                            sdm("");
                        }
                    }
                    repeat (4)
                    {
                        sdm("");
                    }
                    sdm("_ow_clm=$" + _ow_clm_ + ";" + " _ow_row=$" + _ow_row_ + ";" + " _clms=$" + hex_str(_clms) + "; _rows=$" + hex_str(_rows) + ";");
                }
                var _count1 = val(ds_map_find_value(Biome_dm, "_Biome_Count"));
                for (var _k = 0; _k < _count1; _k++)
                {
                    var _val1 = val(ds_map_find_value(Biome_dm, "_Biome" + hex_str(_k + 1)), "undefined");
                    var _dk = _val1 + _area + _str + _str_j;
                    ds_map_set(dm, _dk + "_Clm", _ow_clm);
                    ds_map_set(dm, _dk + "_Row", _ow_row);
                    ds_map_set(dm, _dk + "_Clms", _clms);
                    ds_map_set(dm, _dk + "_Rows", _rows);
                    if (_C0)
                    {
                        sdm("    _dk = '" + _val1 + "'+'" + _area + "'+'" + _str + "'+'" + _str_j + "';");
                        sdm("dm[?_dk+STR_Clm]  = _ow_clm;");
                        sdm("dm[?_dk+STR_Row]  = _ow_row;");
                        sdm("dm[?_dk+STR_Clms] = _clms;");
                        sdm("dm[?_dk+STR_Rows] = _rows;");
                        repeat (1)
                        {
                            sdm("");
                        }
                    }
                }
                if (0 && _C0 && !_encounterareas_started)
                {
                    sdm("// _val is 2 bytes");
                    sdm("// $(FF)FF: the sub area (Example: West 1: West-North, West 2: West-South)");
                    sdm("// $FF(FF): the index of g.dl_area_name");
                }
                var _val = (str_hex(_str) << 8) | _idx;
                ds_grid_set_region(dg_area, _ow_clm, _ow_row, (_ow_clm + _clms) - 1, (_ow_row + _rows) - 1, _val);
                if (_C0)
                {
                    var _str1 = "ds_grid_set_region(dg_area";
                    _str1 += ", _ow_clm,_ow_row";
                    _str1 += ", (_ow_clm+_clms)-1";
                    _str1 += ",(_ow_row+_rows)-1";
                    _str1 += (", $" + hex_str(_val));
                    _str1 += ");";
                    _str1 += " // value is 2 bytes. $(FF)FF: the sub area (Example: West 1: West-North, West 2: West-South). $FF(FF): the index of g.dl_area_name";
                    sdm(_str1);
                }
                _encounterareas_started = 1;
            }
        }
        else
        {
            if (_layer_type == "tilelayer")
            {
                _dl_prop_data = ds_map_find_value(_dm_layer_data, "properties");
            }
            else if (_layer_type == "objectgroup")
            {
                _dl_prop_data = ds_map_find_value(_dm_obj_data, "properties");
            }
            if (!is_undefined(_dl_prop_data))
            {
                var _k = ds_list_size(_dl_prop_data) - 1;
                while (_k >= 0)
                {
                    _dm_prop_data = ds_list_find_value(_dl_prop_data, _k);
                    var _prop_name = ds_map_find_value(_dm_prop_data, "name");
                    var _prop_value = ds_map_find_value(_dm_prop_data, "value");
                    ds_map_set(_dm_prop_value, _prop_name, _prop_value);
                    ds_map_clear(_dm_prop_data);
                    _k--;
                }
            }
            if (string_pos("_Scene_OWRC", _layer_name))
            {
                var _data = ds_map_find_value(_dm_prop_value, "_RmName");
                if (!is_undefined(_data))
                {
                    if (_C2 && !_sceneowrc_started)
                    {
                        repeat (8)
                        {
                            sdm("");
                        }
                        sdm("// STR_Scene+STR_OWRC");
                        sdm("// This is an exit obj that's soley here to ");
                        sdm("// indicate the owrc of a scene so pause menu ");
                        sdm("// map will acurately show the ow position of PC.");
                        sdm("// _data Example: '_WestA_FF'");
                        sdm("// _data Example: '_WestA_FA,_WestA_F4,_WestA_F3'  (all share same owrc)");
                    }
                    if (_C2)
                    {
                        repeat (1)
                        {
                            sdm("");
                        }
                        sdm("_owrc = $" + _owrc_ + ";");
                    }
                    var _len1 = string_length("_WestA_") + 2;
                    var _len2 = _len1 + 1;
                    _count = string_count(",", _data) + 1;
                    for (var _k = 0; _k < _count; _k++)
                    {
                        var _rm_name = string_copy(_data, 1 + (_len2 * _k), _len1);
                        ds_map_set(g.dm_rm, _rm_name + "_OWRC", _owrc);
                        if (_C2)
                        {
                            sdm("g.dm_rm[?'" + _rm_name + "'+STR_OWRC] = _owrc;");
                        }
                    }
                    _sceneowrc_started = 1;
                }
            }
            else
            {
                var _info = val(ds_map_find_value(_dm_prop_value, "_Info"), "");
                if (_C0)
                {
                    if (_layer_name == "_Raft" && !_raft_started)
                    {
                        repeat (8)
                        {
                            sdm("");
                        }
                        sdm("// Raft data examples: '0101', '0102'");
                        sdm("// Raft tiles are in pairs: (01)01 Set num, 01(01) Member num 1 or 2");
                        sdm("// Member 1 is always N or W of member 2");
                        repeat (1)
                        {
                            sdm("");
                        }
                    }
                    if (string_pos("_Exit", _layer_name) && !string_pos("_Hidden_Exits_Help", _layer_name) && !_exits_started)
                    {
                        repeat (8)
                        {
                            sdm("");
                        }
                    }
                }
                var _tsrc_raw;
                if (_layer_type == "tilelayer")
                {
                    _tsrc_raw = ds_list_find_value(_dl_data, _j);
                }
                else if (_layer_type == "objectgroup")
                {
                    _tsrc_raw = ds_map_find_value(_dm_obj_data, "gid");
                }
                var _tsrc = _tsrc_raw;
                if (_tsrc != 0)
                {
                    _tsrc--;
                    _tsrc &= 1073741823;
                    _tsrc = abs(_tsrc);
                    var _val = hex_str(_tsrc >> 8);
                    var _ts = ds_map_find_value(_dm_ts_info, _val + _STR_IDX);
                    var _name = ds_map_find_value(_dm_ts_info, _val + _STR_NAME);
                    _list_idx_of_ts = max(ds_list_find_index(g.dl_tileset, _ts), TILESET1_TS_IDX);
                    _tsrc &= 255;
                    if (string_pos("CHANGE", _layer_name))
                    {
                        if (string_pos("BOOTS01", _layer_name))
                        {
                            var _idx = ds_grid_width(dg_ChangeTiles_Boots);
                            ds_grid_resize(dg_ChangeTiles_Boots, _idx + 1, ds_grid_height(dg_ChangeTiles_Boots));
                            _val = 0;
                            _str = "SOLID_";
                            var _pos = string_pos(_str, _layer_name);
                            if (_pos)
                            {
                                _val = str_hex(string_copy(_layer_name, _pos + string_length(_str), 2));
                            }
                            ds_grid_set(dg_ChangeTiles_Boots, _idx, 0, _owrc);
                            ds_grid_set(dg_ChangeTiles_Boots, _idx, 1, _val);
                            ds_grid_set(dg_ChangeTiles_Boots, _idx, 2, TSRC_WATER01);
                            ds_grid_set(dg_ChangeTiles_Boots, _idx, 3, _ts);
                            continue;
                        }
                    }
                    else if (string_pos("tile_marker", _name) && !string_pos("AREA_NAMES", _layer_name) && !string_pos("_Hidden_Exits_Help", _layer_name) && _tsrc & 128)
                    {
                        _tsrc = -1;
                    }
                    if (_tsrc == 255)
                    {
                        _tsrc = -1;
                    }
                    _tsrc++;
                }
                if (_tsrc != 0)
                {
                    _tsrc--;
                    if (_C0 && _layer_name == "_Monster" && !_RiverDevil_started)
                    {
                        repeat (8)
                        {
                            sdm("");
                        }
                    }
                    if (string_pos("_Hidden_Exits_Help", _layer_name))
                    {
                        var _idx = ds_grid_width(HiddenExitIndicator_dg);
                        ds_grid_resize(HiddenExitIndicator_dg, _idx + 1, ds_grid_height(HiddenExitIndicator_dg));
                        ds_grid_set(HiddenExitIndicator_dg, _idx, 0, _ow_clm);
                        ds_grid_set(HiddenExitIndicator_dg, _idx, 1, _ow_row);
                        _dg_hidden_exits_help_started = 1;
                        continue;
                    }
                    if (string_pos("AREA_NAMES", _layer_name))
                    {
                        _tsrc &= 255;
                        var _idx = _tsrc - 160;
                        var _name = ds_list_find_value(_dl_AreaNames, _idx);
                        ds_grid_set(dg_AreaNames, _ow_clm, _ow_row, _name);
                        _dg_AreaNames_started = 1;
                        continue;
                    }
                    if (_layer_name == "_Solid")
                    {
                        ds_grid_set(dg_solid_def, _ow_clm, _ow_row, _tsrc & 255);
                        _solid_started = 1;
                        continue;
                    }
                    if (string_pos("_BG", _layer_name))
                    {
                        _tsrc0 = (_list_idx_of_ts << 8) | _tsrc;
                        ds_grid_clear(dg_tsrc_def, _tsrc0);
                        if (_C0)
                        {
                            repeat (3)
                            {
                                sdm("");
                            }
                            sdm("// Clear with whatever tsrc was on the 'BG' layer. $0580 == (($05<<8)|TSRC_WATE01) == `TSRC_WATER01`");
                            sdm("ds_grid_clear(dg_tsrc_def,$" + hex_str(_tsrc0) + ");");
                        }
                        break;
                    }
                    switch (_layer_name)
                    {
                        case "_Boulder":
                            ds_map_set(dm, _owrc_ + "_TSRC" + "_Under" + "_Boulder", ds_grid_get(dg_tsrc_def, _ow_clm, _ow_row));
                            var _idx = ds_grid_width(_dg_tsrcub);
                            ds_grid_resize(_dg_tsrcub, _idx + 1, ds_grid_height(_dg_tsrcub));
                            ds_grid_set(_dg_tsrcub, _idx, 0, _owrc);
                            ds_grid_set(_dg_tsrcub, _idx, 1, ds_grid_get(dg_tsrc_def, _ow_clm, _ow_row));
                            break;
                        case "_Monster":
                            ds_map_set(dm, _owrc_ + "_TSRC" + "_Under" + "_River_Devil", ds_grid_get(dg_tsrc_def, _ow_clm, _ow_row));
                            _RiverDevil_started = 1;
                            break;
                    }
                    if (_layer_name == "_Boulder")
                    {
                        var _idx = ds_grid_width(dg_boulders);
                        ds_grid_resize(dg_boulders, _idx + 1, ds_grid_height(dg_boulders));
                        ds_grid_set(dg_boulders, _idx, 0, _owrc);
                        ds_grid_set(dg_boulders, _idx, 1, 1);
                        ds_grid_set(dg_boulders, _idx, 2, ds_grid_get(dg_tsrc_def, _ow_clm, _ow_row));
                    }
                    _tsrc0 = (_list_idx_of_ts << 8) | _tsrc;
                    if (_C1 && !_list_idx_of_ts)
                    {
                        _tsrc0 = (TILESET1_TS_IDX << 8) | _tsrc;
                    }
                    ds_grid_set(dg_tsrc_def, _ow_clm, _ow_row, _tsrc0);
                }
                if (_layer_type == "objectgroup")
                {
                    var _Solid = ds_map_find_value(_dm_prop_value, "_Solid");
                    if (!is_undefined(_Solid))
                    {
                        ds_grid_set(dg_solid_def, _ow_clm, _ow_row, _Solid);
                    }
                }
                if (_layer_name == "_Boulder")
                {
                    if (string_pos("_Rauru_Boulder", _info))
                    {
                        ds_map_set(dm, "_RauruPass_OWRC", _owrc);
                        switch (global.Rando_RauruPass_VER)
                        {
                            case 2:
                                ds_map_set(dm, "_Rando_River_Devil_OWRC", _owrc);
                                ds_map_set(dm, "_Rando_River_Devil_TSRC", (TILESET2_TS_IDX << 8) | 248);
                                ds_map_set(dm, _owrc_ + "_TSRC" + "_Under" + "_River_Devil", (TILESET1_TS_IDX << 8) | 212);
                                break;
                            case 3:
                                break;
                        }
                    }
                }
                else if (_layer_name == "_Monster")
                {
                    if (string_pos("_River_Devil", _info))
                    {
                        _str = string_copy(_info, 3, 2);
                        ds_map_set(dm, _owrc_ + "_River_Devil" + "_State", 1);
                        ds_map_set(dm, "_OWRC_River_Devil" + _str, _owrc);
                        ds_map_set(dm, _owrc_ + "_River_Devil", str_hex(_str));
                    }
                }
                else if (string_pos("_Raft", _layer_name))
                {
                    if (_C0 && !_owrc_printed)
                    {
                        _owrc_printed = 1;
                        repeat (4)
                        {
                            sdm("");
                        }
                        Overworld_init_data_1a(_owrc);
                    }
                    var _prop_value = str_hex(ds_map_find_value(_dm_prop_value, "_Raft"));
                    ds_map_set(dm, _owrc_ + "_Raft", _prop_value);
                    if (_C0)
                    {
                        sdm("dm[?_owrc_+STR_Raft] = $" + hex_str(_prop_value) + ";");
                    }
                    ds_map_set(dm, "_Raft" + hex_str(_prop_value) + "_OWRC", _owrc);
                    if (_C0)
                    {
                        sdm("dm[?STR_Raft+'" + hex_str(_prop_value) + "'+STR_OWRC] = _owrc;");
                    }
                    if (_C0)
                    {
                        repeat (1)
                        {
                            sdm("");
                        }
                    }
                    _raft_started = 1;
                }
                else if (string_pos("_Exit", _layer_name) && !string_pos("_Hidden_Exits_Help", _layer_name))
                {
                    var _Open = ds_map_find_value(_dm_prop_value, "_Open");
                    var _CutScene = ds_map_find_value(_dm_prop_value, "_CutScene");
                    var _RmName = ds_map_find_value(_dm_prop_value, "_RmName");
                    var _AccessRm = ds_map_find_value(_dm_prop_value, "_AccessRm");
                    var _AccessOw = ds_map_find_value(_dm_prop_value, "_AccessOw");
                    if (is_undefined(_Open))
                    {
                        _Open = 0;
                    }
                    if (is_undefined(_CutScene))
                    {
                        _CutScene = 0;
                    }
                    if (!is_undefined(_RmName) && !is_undefined(_AccessRm) && !is_undefined(_AccessOw))
                    {
                        _AccessRm = string_lettersdigits(_AccessRm);
                        _AccessOw_len = string_length(_AccessOw);
                        if (_AccessRm != "0")
                        {
                            if (_C0 && !_owrc_printed)
                            {
                                _owrc_printed = 1;
                                repeat (4)
                                {
                                    sdm("");
                                }
                                Overworld_init_data_1a(_owrc);
                                sdm("_scene_id = '" + _RmName + "';");
                            }
                            ds_map_set(dm, _owrc_ + "_Open", _Open);
                            if (_C0)
                            {
                                sdm("dm[?_owrc_+STR_Open]             = $" + hex_str(_Open) + ";");
                            }
                            ds_map_set(dm, _owrc_ + "_Open" + "_Default", _Open);
                            if (_C0)
                            {
                                sdm("dm[?_owrc_+STR_Open+STR_Default] = $" + hex_str(_Open) + ";");
                            }
                            ds_map_set(dm, _owrc_ + "_CutScene", _CutScene);
                            if (_C0)
                            {
                                sdm("dm[?_owrc_+STR_CutScene] = '" + hex_str(_CutScene) + "';");
                            }
                            ds_map_set(dm, _owrc_ + "_RmName", _RmName);
                            if (_C0)
                            {
                                sdm("dm[?_owrc_+STR_RmName]   = _scene_id;");
                            }
                            ds_map_set(dm, _owrc_ + "_AccessRm", _AccessRm);
                            if (_C0)
                            {
                                sdm("dm[?_owrc_+STR_AccessRm] = '" + _AccessRm + "';");
                            }
                            if (string_pos("_Special_Encounter", _info))
                            {
                                ds_map_set(dm, _owrc_ + "_Special" + "_Encounter", _RmName);
                                if (_C0)
                                {
                                    sdm("dm[?_owrc_+STR_Special+STR_Encounter] = _scene_id;");
                                }
                            }
                            if (string_pos("NO_ENCOUNTER", _info))
                            {
                                ds_map_set(dm, _owrc_ + "NO_ENCOUNTER", 1);
                                if (_C0)
                                {
                                    sdm("dm[?_owrc_+dk_NO_ENCOUNTER] = 1; // dk_NO_ENCOUNTER:  Can't use encounter skip exploit for this exit");
                                }
                            }
                            if (_C0 && !_exits_started)
                            {
                                sdm("");
                                sdm("//          _move_dir   1      2      4      8");
                                sdm("// _AccessRm Example: '20' + '10' + '20' + '10'");
                            }
                            var _k = (string_length(_AccessRm) >> 1) - 1;
                            while (_k >= 0)
                            {
                                var _exit_num = string_copy(_AccessRm, (_k << 1) + 1, 2);
                                if (_exit_num != "FF")
                                {
                                    var _exit_name = _RmName + _exit_num;
                                    var _datakey = hex_str(1 << _k);
                                    ds_map_set(dm, _owrc_ + _datakey + "_Exit", _exit_name);
                                    if (_C0)
                                    {
                                        sdm("dm[?_owrc_+'" + _datakey + "'+STR_Exit] = _scene_id+'" + _exit_num + "'; // goto rm exit.  datakey example: owrc + ow move_dir  + '_Exit'");
                                    }
                                }
                                _k--;
                            }
                        }
                        var _DEBUG1 = 0 && _RmName == "_WestA_01";
                        if (_DEBUG1)
                        {
                            _db_str = "owrc $" + _owrc_ + ", row $" + _ow_row_ + " clm $" + _ow_clm_ + ".  ";
                            _db_str += ('_AccessOw "' + _AccessOw + '"');
                            sdm(_RmName + ":  " + _db_str);
                        }
                        if (_AccessOw_len)
                        {
                            if (_C2 && !_owrc_printed)
                            {
                                _owrc_printed = 1;
                                if (_C0)
                                {
                                    repeat (2)
                                    {
                                        sdm("");
                                    }
                                }
                                else
                                {
                                    repeat (2)
                                    {
                                        sdm("");
                                    }
                                }
                                if (_C2 && !_exits_started)
                                {
                                    repeat (4)
                                    {
                                        sdm("");
                                    }
                                }
                                Overworld_init_data_1a(_owrc);
                                sdm("_scene_id = '" + _RmName + "';");
                            }
                            var _pos = string_pos(",", _AccessOw);
                            var _len = _pos + 1;
                            _count = _AccessOw_len div _len;
                            var _k = _count - 1;
                            while (_k >= 0)
                            {
                                _str = string_copy(_AccessOw, (_k * _len) + 1, _len);
                                var _exit_num = string_copy(_str, 1, 2);
                                var _exit_name = _RmName + _exit_num;
                                var _roff = str_hex(string_copy(_str, 4, 2)) * sign_(string_char_at(_str, 3) == "+");
                                var _coff = str_hex(string_copy(_str, 7, 2)) * sign_(string_char_at(_str, 6) == "+");
                                var _val = ((_ow_row + _roff) << 8) | (_ow_clm + _coff);
                                if (is_undefined(ds_map_find_value(g.dm_rm, _RmName + "_OWRC")))
                                {
                                    ds_map_set(g.dm_rm, _RmName + "_OWRC", _owrc);
                                    if (_C2)
                                    {
                                        sdm("g.dm_rm[?_scene_id+STR_OWRC]           = _owrc;             // scene owrc");
                                    }
                                }
                                ds_map_set(g.dm_rm, _exit_name + "_OWRC", _val);
                                if (_C2)
                                {
                                    sdm("g.dm_rm[?_scene_id+'" + _exit_num + "'+STR_OWRC]      = $" + hex_str(_val, 4) + ";             // goto owrc");
                                }
                                ds_map_set(g.dm_rm, _exit_name + "_ow_dir", str_hex(string_char_at(_str, _pos - 1)));
                                if (_C2)
                                {
                                    sdm("g.dm_rm[?_scene_id+'" + _exit_num + "'+STR_ow_dir]    = $" + hex_str(str_hex(string_char_at(_str, _pos - 1))) + ";               // goto ow facing dir");
                                }
                                ds_map_set(g.dm_rm, _exit_name + "_goto_reen", "_OvrwA_" + _owrc_);
                                if (_C2)
                                {
                                    sdm("g.dm_rm[?_scene_id+'" + _exit_num + "'+STR_goto_reen] = Area_OvrwA+_owrc_; // goto ow exit");
                                }
                                if (_DEBUG1)
                                {
                                    _db_str = _str + ": " + " goto owrc $" + hex_str(_val, 4) + ", ";
                                    _db_str += ("roff " + string(_roff) + " coff " + string(_coff) + ", ");
                                    _db_str += ("goto row:$" + hex_str((_ow_row + _roff) << 8) + " goto clm:$" + hex_str(_ow_clm + _coff) + " ");
                                    sdm(_db_str);
                                }
                                _k--;
                            }
                        }
                        if (string_length(_info) && string_pos("_Rando", _info))
                        {
                            ds_map_set(dm, "_Rando_Exit_Count", val(ds_map_find_value(dm, "_Rando_Exit_Count")) + 1);
                            var _num = val(ds_map_find_value(dm, "_Rando_Exit_Count"));
                            ds_map_set(dm, "_Rando_Exit" + hex_str(_num) + "_OWRC", _owrc);
                            ds_map_set(dm, _owrc_ + "_Rando" + "_Exit" + "_Num", _num);
                        }
                    }
                    _exits_started = 1;
                }
                if (string_length(_info))
                {
                    _str = "_Fast_Travel";
                    if (string_pos(_str, _info))
                    {
                        if (_C0 && !_owrc_printed)
                        {
                            _owrc_printed = 1;
                            Overworld_init_data_1a(_owrc);
                        }
                        var _pos = string_pos(_str, _info) + string_length(_str);
                        var _datakey = strR(_info, _pos);
                        ds_map_set(dm, "_OWRC" + _datakey, _owrc);
                        if (_C0)
                        {
                            sdm("dm[?STR_OWRC+'" + _datakey + "'] = _owrc; // datakey example: '_OWRC_Fast_Travel_03'");
                        }
                    }
                    else
                    {
                        var _str1 = "_Boulder_Circle";
                        var _str2 = "_Forest_Hammer";
                        if (string_pos("_Town", _info))
                        {
                            _str = "_Town";
                        }
                        else if (string_pos("_Palace", _info))
                        {
                            _str = "_Palace";
                        }
                        else if (string_pos(_str2, _info))
                        {
                            _str = _str2;
                        }
                        else if (string_pos(_str1, _info))
                        {
                            _str = _str1;
                        }
                        else
                        {
                            _str = 0;
                        }
                        if (is_string(_str))
                        {
                            var _datakey;
                            if (_str == _str1)
                            {
                                _datakey = string_copy(_info, 1, string_length(_str1) + 3);
                                _datakey = "_OWRC" + _datakey;
                                var _pos = str_hex(string_copy(_info, string_length(_str1) + 2, 2));
                                ds_list_set(dl_BoulderCircle_OWRC, _pos - 1, _owrc);
                                if (_pos == 1)
                                {
                                    BoulderCircle_center_OWRC = _owrc + 768;
                                }
                            }
                            else if (_str == _str2)
                            {
                                if (_C0 && !_owrc_printed)
                                {
                                    _owrc_printed = 1;
                                    Overworld_init_data_1a(_owrc);
                                }
                                ds_map_set(dm, _str2 + _owrc_, _info);
                                if (_C0)
                                {
                                    sdm("dm[?'" + _str2 + "'+_owrc_] = '" + _info + "'; // info example: '_Forest_Hammer_0101'");
                                }
                                _datakey = "_OWRC" + _info;
                            }
                            else
                            {
                                var _pos = string_pos(_str, _info) + string_length(_str);
                                _datakey = "_OWRC";
                                _datakey += strR(_info, _pos);
                                _datakey += string_copy(_info, 3, 2);
                            }
                            ds_map_set(dm, _datakey, _owrc);
                            if (_C0 && _str != _str1)
                            {
                                if (!_owrc_printed)
                                {
                                    _owrc_printed = 1;
                                    Overworld_init_data_1a(_owrc);
                                }
                                sdm("dm[?'" + _datakey + "'] = _owrc; // datakey example: '_OWRC_Parapa_Palace01'");
                            }
                        }
                    }
                }
                ds_map_clear(_dm_prop_value);
            }
        }
    }
}
var _dm_save_data;
if (_C1)
{
    _dm_save_data = ds_map_create();
}
if (_C0)
{
    repeat (8)
    {
        sdm("");
    }
    for (var _i = 1; _i < 256; _i++)
    {
        _values_were_set = 0;
        var _owrc = ds_map_find_value(dm, "_OWRC_River_Devil" + hex_str(_i));
        if (!is_undefined(_owrc))
        {
            var _owrc_ = hex_str(_owrc, 4);
            _owrc_ = string_repeat("0", 4 - string_length(_owrc_)) + _owrc_;
            Overworld_init_data_1a(_owrc);
            sdm("dm[?_owrc_+STR_River_Devil+STR_State] = 1;");
            sdm("dm[?STR_OWRC+STR_River_Devil+'" + hex_str(_i) + "'] = _owrc;");
            sdm("dm[?_owrc_+STR_River_Devil] = $" + hex_str(_i) + ";");
            sdm("dm[?_owrc_+STR_TSRC+STR_Under+STR_River_Devil] = $" + hex_str(val(ds_map_find_value(dm, hex_str(_owrc, 4) + "_TSRC" + "_Under" + "_River_Devil"))) + ";");
            _values_were_set = 1;
            if (_values_were_set)
            {
                repeat (1)
                {
                    sdm("");
                }
            }
        }
        else
        {
            break;
        }
    }
    if (!is_undefined(ds_map_find_value(dm, "_Rando_River_Devil_OWRC")))
    {
        _values_were_set = 0;
        var _owrc = ds_map_find_value(dm, "_Rando_River_Devil_OWRC");
        var _owrc_ = hex_str(_owrc, 4);
        _owrc_ = string_repeat("0", 4 - string_length(_owrc_)) + _owrc_;
        Overworld_init_data_1a(_owrc);
        sdm("dm[?STR_Rando+STR_River_Devil+STR_OWRC] = _owrc;");
        sdm("dm[?STR_Rando+STR_River_Devil+STR_TSRC] = $" + hex_str(val(ds_map_find_value(dm, "_Rando_River_Devil_TSRC"))) + ";");
        sdm("dm[?_owrc_+STR_TSRC+STR_Under+STR_River_Devil] = (TILESET1_TS_IDX<<8) | TSRC_PATH02;");
        _values_were_set = 1;
    }
}
if (_C0)
{
    var _count1 = val(ds_map_find_value(dm, "_Rando_Exit_Count"));
    if (_count1)
    {
        _values_were_set = 0;
        repeat (8)
        {
            sdm("");
        }
        sdm("dm[?STR_Rando+STR_Exit+STR_Count] = $" + hex_str(_count1) + ";");
        for (var _i = 1; _i <= _count1; _i++)
        {
            _values_were_set = 0;
            var _owrc = ds_map_find_value(dm, "_Rando_Exit" + hex_str(_i) + "_OWRC");
            if (!is_undefined(_owrc))
            {
                repeat (1)
                {
                    sdm("");
                }
                var _owrc_ = hex_str(_owrc, 4);
                _owrc_ = string_repeat("0", 4 - string_length(_owrc_)) + _owrc_;
                Overworld_init_data_1a(_owrc);
                sdm("dm[?STR_Rando+STR_Exit+'" + hex_str(_i) + "'+STR_OWRC] = _owrc;");
                sdm("dm[?_owrc_+STR_Rando+STR_Exit+STR_Num] = $" + hex_str(_i) + ";");
                _values_were_set = 1;
            }
        }
    }
}
if (_C0)
{
    repeat (8)
    {
        sdm("");
    }
    var _count1 = ds_grid_width(_dg_tsrcub);
    var _count2 = ds_grid_height(_dg_tsrcub);
    for (var _i = 0; _i < _count1; _i++)
    {
        _values_were_set = 0;
        if (_i && !(_i & 15))
        {
            repeat (1)
            {
                sdm("");
            }
        }
        var _owrc = ds_grid_get(_dg_tsrcub, _i, 0);
        var _tsrc = ds_grid_get(_dg_tsrcub, _i, 1);
        sdm("dm[?'" + hex_str(_owrc, 4) + "'+STR_TSRC+STR_Under+STR_Boulder] = $" + hex_str(_tsrc) + ";");
        _values_were_set = 1;
    }
    ds_grid_destroy(_dg_tsrcub);
    _dg_tsrcub = undefined;
}
if (_C2)
{
    var _count1 = ds_grid_width(dg_boulders);
    var _count2 = ds_grid_height(dg_boulders);
    if (_C0)
    {
        repeat (8)
        {
            sdm("");
        }
        sdm("ds_grid_resize(dg_boulders, $" + hex_str(_count1) + ",$" + hex_str(_count2) + ");");
        repeat (1)
        {
            sdm("");
        }
        for (var _i = 0; _i < _count1; _i++)
        {
            _values_were_set = 0;
            for (var _j = 0; _j < 3; _j++)
            {
                if (_i && !(_i & 15) && !_j)
                {
                    repeat (1)
                    {
                        sdm("");
                    }
                }
                var _val = ds_grid_get(dg_boulders, _i, _j);
                sdm("dg_boulders[#$" + hex_str(_i) + ",$" + hex_str(_j) + "] = $" + hex_str(_val) + ";");
                _values_were_set = 1;
            }
            if (_values_were_set)
            {
                repeat (1)
                {
                    sdm("");
                }
            }
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "dg_boulders", ds_grid_write(dg_boulders));
        repeat (4)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'dg_boulders'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(dg_boulders, _data);");
    }
    repeat (4)
    {
        sdm("");
    }
    sdm("   BoulderCircle_center_OWRC = $" + hex_str(BoulderCircle_center_OWRC, 4) + ";");
    if (_C0)
    {
        repeat (1)
        {
            sdm("");
        }
    }
    _count1 = ds_list_size(dl_BoulderCircle_OWRC);
    for (var _i = 0; _i < _count1; _i++)
    {
        _values_were_set = 0;
        if (_i && !(_i & 15))
        {
            repeat (1)
            {
                sdm("");
            }
        }
        var _owrc = ds_list_find_value(dl_BoulderCircle_OWRC, _i);
        var _owrc_ = hex_str(_owrc, 4);
        _owrc_ = string_repeat("0", 4 - string_length(_owrc_)) + _owrc_;
        sdm("dl_BoulderCircle_OWRC[|$" + hex_str(_i) + "]  = $" + _owrc_ + ";");
        var _datakey = "_OWRC_Boulder_Circle_" + hex_str(_i + 1);
        _owrc = ds_map_find_value(dm, _datakey);
        if (_C0 && !is_undefined(_owrc))
        {
            _owrc_ = hex_str(_owrc, 4);
            _owrc_ = string_repeat("0", 4 - string_length(_owrc_)) + _owrc_;
            sdm("dm[?'" + _datakey + "'] = $" + _owrc_ + "; // datakey example: _OWRC_Boulder_Circle_03");
        }
        if (_C0)
        {
            repeat (1)
            {
                sdm("");
            }
        }
    }
}
if (_C2)
{
    var _count1 = ds_grid_width(HiddenExitIndicator_dg);
    var _count2 = ds_grid_height(HiddenExitIndicator_dg);
    if (_C0)
    {
        repeat (8)
        {
            sdm("");
        }
        sdm("ds_grid_resize(HiddenExitIndicator_dg, $" + hex_str(_count1) + ",$" + hex_str(_count2) + ");");
        sdm("ds_grid_clear (HiddenExitIndicator_dg, 0);");
        repeat (1)
        {
            sdm("");
        }
        for (var _i = 0; _i < _count1; _i++)
        {
            _values_were_set = 0;
            for (var _j = 0; _j < 2; _j++)
            {
                if (_i && !(_i & 15) && !_j)
                {
                    repeat (1)
                    {
                        sdm("");
                    }
                }
                var _val = ds_grid_get(HiddenExitIndicator_dg, _i, _j);
                sdm("HiddenExitIndicator_dg[#$" + hex_str(_i) + ",$" + hex_str(_j) + "] = $" + hex_str(_val) + ";");
                _values_were_set = 1;
            }
            if (_values_were_set)
            {
                repeat (1)
                {
                    sdm("");
                }
            }
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "HiddenExitIndicator_dg", ds_grid_write(HiddenExitIndicator_dg));
        repeat (4)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'HiddenExitIndicator_dg'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(HiddenExitIndicator_dg, _data);");
    }
}
if (_C2)
{
    var _count1 = ds_grid_width(dg_ChangeTiles_Boots);
    var _count2 = ds_grid_height(dg_ChangeTiles_Boots);
    if (_C0)
    {
        repeat (12)
        {
            sdm("");
        }
        sdm("_count1 = $" + hex_str(_count1) + ";");
        sdm("_count2 = $" + hex_str(_count2) + ";");
        sdm("ds_grid_resize(dg_ChangeTiles_Boots, _count1,_count2);");
        repeat (1)
        {
            sdm("");
        }
        sdm("for(_i=0; _i<_count1; _i++)");
        sdm("{");
        sdm("    dg_ChangeTiles_Boots[#_i,1] = $00;");
        sdm("    dg_ChangeTiles_Boots[#_i,2] = TSRC_WATER01;");
        sdm("    dg_ChangeTiles_Boots[#_i,3] = $26;");
        sdm("}");
        repeat (1)
        {
            sdm("");
        }
        for (var _i = 0; _i < _count1; _i++)
        {
            for (var _j = 0; _j < 4; _j++)
            {
                if (_i && !(_i & 15) && !_j)
                {
                    repeat (1)
                    {
                        sdm("");
                    }
                }
                var _val = ds_grid_get(dg_ChangeTiles_Boots, _i, _j);
                if ((_j == 1 && _val == 0) || (_j == 2 && _val == TSRC_WATER01) || (_j == 3 && _val == 38))
                {
                    continue;
                }
                var _val1 = hex_str(_i);
                _val1 = string_repeat("0", 4 - string_length(_val1)) + _val1;
                sdm("dg_ChangeTiles_Boots[#$" + _val1 + ",$" + hex_str(_j) + "] = $" + hex_str(_val) + ";");
            }
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "dg_ChangeTiles_Boots", ds_grid_write(dg_ChangeTiles_Boots));
        repeat (4)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'dg_ChangeTiles_Boots'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(dg_ChangeTiles_Boots, _data);");
    }
}
if (_C2)
{
    var _count1 = ds_grid_width(dg_tsrc_def);
    var _count2 = ds_grid_height(dg_tsrc_def);
    if (_C0)
    {
        repeat (12)
        {
            sdm("");
        }
        sdm("_count1 = $" + hex_str(_count1) + ";");
        sdm("_count2 = $" + hex_str(_count2) + ";");
        sdm("ds_grid_resize(dg_tsrc_def, _count1,_count2);");
        sdm("ds_grid_clear( dg_tsrc_def, TSRC_WATER01);");
        sdm("ds_grid_copy(  dg_tsrc, dg_tsrc_def);");
        repeat (1)
        {
            sdm("");
        }
        sdm("ds_list_clear(_dl1);");
        for (var _j = 0; _j < _count2; _j++)
        {
            if (!(_j & 15))
            {
                sdm("// ROWS $" + hex_str(_j) + "-$" + hex_str(_j + 15));
            }
            var _str1 = "'";
            for (var _i = 0; _i < _count1; _i++)
            {
                var _tsrc = ds_grid_get(dg_tsrc_def, _i, _j);
                if (_i)
                {
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "+";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                }
                var _str2 = hex_str(_tsrc);
                if (!((_tsrc >> 8) & 255))
                {
                    _str2 = TILESET1_TS_IDX_ + _str2;
                }
                _str1 += _str2;
            }
            _str1 += "'";
            sdm("ds_list_add(_dl1," + _str1 + ");");
        }
        repeat (1)
        {
            sdm("");
        }
        repeat (1)
        {
            sdm("");
        }
        sdm("for(_j=0; _j<_count2; _j++) // Each row of tiles");
        sdm("{");
        sdm("    _str1 = _dl1[|_j];");
        sdm("    for(_i=0; _i<_count1; _i++) // Each clm of tiles");
        sdm("    {");
        sdm("        _str2 = string_copy(_str1,(_i<<2)+1,4);");
        sdm("        dg_tsrc_def[#_i,_j] = str_hex(_str2);");
        sdm("    }");
        sdm("}");
        repeat (1)
        {
            sdm("");
        }
        sdm("ds_grid_copy(dg_tsrc, dg_tsrc_def);");
        repeat (4)
        {
            sdm("");
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "dg_tsrc_def", ds_grid_write(dg_tsrc_def));
        repeat (4)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'dg_tsrc_def'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(dg_tsrc_def, _data);");
        sdm("ds_grid_copy(dg_tsrc, dg_tsrc_def);");
    }
}
if (_C2)
{
    var _count1 = ds_grid_width(dg_solid_def);
    var _count2 = ds_grid_height(dg_solid_def);
    if (_C0)
    {
        repeat (8)
        {
            sdm("");
        }
        sdm("_count1 = $" + hex_str(_count1) + ";");
        sdm("_count2 = $" + hex_str(_count2) + ";");
        sdm("ds_grid_resize(dg_solid_def, _count1,_count2);");
        sdm("ds_grid_clear( dg_solid_def, 0);");
        sdm("ds_grid_copy(  dg_solid, dg_solid_def);");
        repeat (1)
        {
            sdm("");
        }
        sdm("ds_list_clear(_dl1);");
        for (var _j = 0; _j < _count2; _j++)
        {
            if (!(_j & 15))
            {
                sdm("// ROWS $" + hex_str(_j) + "-$" + hex_str(_j + 15));
            }
            var _str1 = "'";
            for (var _i = 0; _i < _count1; _i++)
            {
                var _val = ds_grid_get(dg_solid_def, _i, _j);
                if (_i)
                {
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "+";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                }
                _str1 += hex_str(_val);
            }
            _str1 += "'";
            sdm("ds_list_add(_dl1," + _str1 + ");");
        }
        repeat (1)
        {
            sdm("");
        }
        repeat (1)
        {
            sdm("");
        }
        sdm("for(_j=0; _j<_count2; _j++) // Each row of tiles");
        sdm("{");
        sdm("    _str1 = _dl1[|_j];");
        sdm("    for(_i=0; _i<_count1; _i++) // Each clm of tiles");
        sdm("    {");
        sdm("        _str2 = string_copy(_str1,(_i<<1)+1,2);");
        sdm("        dg_solid_def[#_i,_j] = str_hex(_str2);");
        sdm("    }");
        sdm("}");
        repeat (1)
        {
            sdm("");
        }
        sdm("ds_grid_copy(dg_solid, dg_solid_def);");
        repeat (4)
        {
            sdm("");
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "dg_solid_def", ds_grid_write(dg_solid_def));
        repeat (2)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'dg_solid_def'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(dg_solid_def, _data);");
        sdm("ds_grid_copy(dg_solid, dg_solid_def);");
    }
}
if (_C1)
{
    ds_map_set(_dm_save_data, "dg_area", ds_grid_write(dg_area));
    repeat (4)
    {
        sdm("");
    }
    sdm("_data = dm_file_data[?'dg_area'];");
    sdm("if(!is_undefined(_data)) ds_grid_read(dg_area, _data);");
}
if (_C2)
{
    var _count1 = ds_grid_width(dg_AreaNames);
    var _count2 = ds_grid_height(dg_AreaNames);
    if (_C0)
    {
        repeat (8)
        {
            sdm("");
        }
        sdm("_count1 = $" + hex_str(_count1) + ";");
        sdm("_count2 = $" + hex_str(_count2) + ";");
        sdm("ds_grid_resize(dg_AreaNames, _count1,_count2);");
        sdm("ds_grid_clear( dg_AreaNames,MapAreaName_DEF);");
        repeat (1)
        {
            sdm("");
        }
        sdm("ds_list_clear(_dl1);");
        for (var _j = 0; _j < _count2; _j++)
        {
            if (!(_j & 15))
            {
                sdm("// ROWS $" + hex_str(_j) + "-$" + hex_str(_j + 15));
            }
            var _str1 = "'";
            for (var _i = 0; _i < _count1; _i++)
            {
                var _val = ds_grid_get(dg_AreaNames, _i, _j);
                var _idx;
                if (_val == "???")
                {
                    _idx = 255;
                }
                else
                {
                    _idx = ds_list_find_index(_dl_AreaNames, _val);
                }
                if (_idx == -1)
                {
                    _idx = 255;
                }
                if (_i)
                {
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "+";
                    }
                    if (!(_i & 15))
                    {
                        _str1 += " ";
                    }
                    if (!(_i & 7))
                    {
                        _str1 += "'";
                    }
                }
                _str1 += hex_str(_idx);
            }
            _str1 += "'";
            sdm("ds_list_add(_dl1," + _str1 + ");");
        }
        repeat (1)
        {
            sdm("");
        }
        repeat (1)
        {
            sdm("");
        }
        sdm("for(_j=0; _j<_count2; _j++) // Each row of tiles");
        sdm("{");
        sdm("    _str1 = _dl1[|_j];");
        sdm("    for(_i=0; _i<_count1; _i++) // Each clm of tiles");
        sdm("    {");
        sdm("        _str2 = string_copy(_str1,(_i<<1)+1,2);");
        sdm("        _idx = str_hex(_str2);");
        sdm("        if (_idx==$FF) continue;//_i. $FF represents MapAreaName_DEF");
        sdm("        dg_AreaNames[#_i,_j] = _dl_AreaNames[|_idx];");
        sdm("    }");
        sdm("}");
        repeat (4)
        {
            sdm("");
        }
    }
    else
    {
        ds_map_set(_dm_save_data, "dg_AreaNames", ds_grid_write(dg_AreaNames));
        repeat (2)
        {
            sdm("");
        }
        sdm("_data = dm_file_data[?'dg_AreaNames'];");
        sdm("if(!is_undefined(_data)) ds_grid_read(dg_AreaNames, _data);");
    }
}
if (_C0)
{
    repeat (8)
    {
        sdm("");
    }
}
if (_C1)
{
    repeat (4)
    {
        sdm("");
    }
}
if (_C1)
{
    _file_name = "OverworldData01.txt";
    ds_map_set(_dm_save_data, "_Map0", json_encode(dm));
    var _encoded = json_encode(_dm_save_data);
    var _file = file_text_open_write(working_directory + _file_name);
    file_text_write_string(_file, _encoded);
    file_text_close(_file);
    ds_map_destroy(_dm_save_data);
    _dm_save_data = undefined;
}
if (!is_undefined(_dm_Tiled_file_data) && _dm_Tiled_file_data != -1)
{
    ds_map_destroy(_dm_Tiled_file_data);
    _dm_Tiled_file_data = undefined;
}
if (g.anarkhyaOverworld_MAIN)
{
    _dm_Tiled_file_data = -1;
    _file_name = "ow_tile_data/anarkhya_OvrwA_00.json";
    if (file_exists(_file_name))
    {
        var _file_data = "";
        var _file = file_text_open_read(working_directory + _file_name);
        while (!file_text_eof(_file))
        {
            _file_data += file_text_readln(_file);
        }
        file_text_close(_file);
        _dm_Tiled_file_data = json_decode(_file_data);
    }
    if (_dm_Tiled_file_data == -1 || !file_exists(_file_name))
    {
        show_debug_message("!!!! WARNING! Overworld_init_data_1(), Failed to get data from '" + _file_name + "' !!!!");
    }
    else
    {
        var _ts_idx = 0;
        var _dl_tsidx = ds_list_create();
        ds_grid_resize(dg_anarkhya_tsrc_def, OW_CLMS, OW_ROWS);
        ds_grid_clear(dg_anarkhya_tsrc_def, 0);
        ds_grid_resize(dg_anarkhya_tsrc, OW_CLMS, OW_ROWS);
        ds_grid_clear(dg_anarkhya_tsrc, 0);
        ds_grid_resize(dg_anarkhya_tsrc_detail_def, OW_CLMS, OW_ROWS);
        ds_grid_clear(dg_anarkhya_tsrc_detail_def, 0);
        ds_grid_resize(dg_anarkhya_tsrc_detail, OW_CLMS, OW_ROWS);
        ds_grid_clear(dg_anarkhya_tsrc_detail, 0);
        _dl_layer_data = ds_map_find_value(_dm_Tiled_file_data, "layers");
        _layer_count = ds_list_size(_dl_layer_data);
        for (_i = 0; _i < _layer_count; _i++)
        {
            _dm_layer_data = ds_list_find_value(_dl_layer_data, _i);
            var _layer_name = ds_map_find_value(_dm_layer_data, "name");
            _dl_data = ds_map_find_value(_dm_layer_data, "data");
            _count_j = ds_list_size(_dl_data);
            for (var _j = 0; _j < _count_j; _j++)
            {
                _str_j = hex_str(_j);
                var _ow_clm = _j % OW_CLMS;
                var _ow_row = _j div OW_CLMS;
                var _owrc = (_ow_row << 8) | _ow_clm;
                var _tile_data = ds_list_find_value(_dl_data, _j);
                if (_tile_data != 0)
                {
                    if (string_pos("BOOTS", _layer_name))
                    {
                        var _idx = ds_grid_width(dg_anarkhya_tsrc_boots);
                        ds_grid_resize(dg_anarkhya_tsrc_boots, _idx + 1, ds_grid_height(dg_anarkhya_tsrc_boots));
                        ds_grid_set(dg_anarkhya_tsrc_boots, _idx, 0, _owrc);
                        ds_grid_set(dg_anarkhya_tsrc_boots, _idx, 1, _tile_data);
                    }
                    else if (string_pos("DETAIL", _layer_name))
                    {
                        ds_grid_set(dg_anarkhya_tsrc_detail_def, _ow_clm, _ow_row, _tile_data);
                    }
                    else
                    {
                        ds_grid_set(dg_anarkhya_tsrc_def, _ow_clm, _ow_row, _tile_data);
                    }
                }
            }
        }
        var _i = ds_grid_width(dg_boulders) - 1;
        while (_i >= 0)
        {
            var _owrc = ds_grid_get(dg_boulders, _i, 0);
            _clm = (_owrc >> 0) & 255;
            _row = (_owrc >> 8) & 255;
            ds_grid_set(dg_anarkhya_tsrc_detail_def, _clm, _row, anarkhya_TSRC_BOULDER);
            _i--;
        }
        ds_grid_copy(dg_anarkhya_tsrc, dg_anarkhya_tsrc_def);
        ds_grid_copy(dg_anarkhya_tsrc_detail, dg_anarkhya_tsrc_detail_def);
        ds_list_destroy(_dl_tsidx);
        _dl_tsidx = undefined;
    }
}
if (!is_undefined(_dm_ts_data))
{
    ds_map_destroy(_dm_ts_data);
    _dm_ts_data = undefined;
}
if (!is_undefined(_dl_ts_data))
{
    ds_list_destroy(_dl_ts_data);
    _dl_ts_data = undefined;
}
if (!is_undefined(_dg_ts_data))
{
    ds_grid_destroy(_dg_ts_data);
    _dg_ts_data = undefined;
}
if (!is_undefined(_dl_data))
{
    ds_list_destroy(_dl_data);
    _dl_data = undefined;
}
if (!is_undefined(_dl_layer_data))
{
    ds_list_destroy(_dl_layer_data);
    _dl_layer_data = undefined;
}
if (!is_undefined(_dm_layer_data))
{
    ds_map_destroy(_dm_layer_data);
    _dm_layer_data = undefined;
}
if (!is_undefined(_dl_prop_data))
{
    ds_list_destroy(_dl_prop_data);
    _dl_prop_data = undefined;
}
if (!is_undefined(_dm_prop_data))
{
    ds_map_destroy(_dm_prop_data);
    _dm_prop_data = undefined;
}
if (!is_undefined(_dm_obj_data))
{
    ds_map_destroy(_dm_obj_data);
    _dm_obj_data = undefined;
}
if (!is_undefined(_dm_prop_value))
{
    ds_map_destroy(_dm_prop_value);
    _dm_prop_value = undefined;
}
if (!is_undefined(_dm_ts_info))
{
    ds_map_destroy(_dm_ts_info);
    _dm_ts_info = undefined;
}
if (!is_undefined(_dl_AreaNames))
{
    ds_list_destroy(_dl_AreaNames);
    _dl_AreaNames = undefined;
}
if (!is_undefined(_dm_Tiled_file_data) && _dm_Tiled_file_data != -1)
{
    ds_map_destroy(_dm_Tiled_file_data);
    _dm_Tiled_file_data = undefined;
}
if (_C1)
{
    sdm("ds_map_destroy(dm_file_data); dm_file_data=undefined;");
    sdm("// ------- AUTOMATED CODE FOR OVERWORLD INIT DATA ENDS HERE -------");
}
if (_C0)
{
    sdm("ds_list_destroy(_dl1); _dl1=undefined;");
}
ds_list_destroy(_dl1);
_dl1 = undefined;
ds_list_destroy(_dl2);
_dl2 = undefined;
if (_C0)
{
    sdm("ds_list_destroy(_dl_AreaNames); _dl_AreaNames=undefined;");
}
if (_C2)
{
    repeat (16)
    {
        sdm("");
    }
}
