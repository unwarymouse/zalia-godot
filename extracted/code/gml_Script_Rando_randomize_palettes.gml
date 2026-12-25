if (Palette_WILL_RANDOMIZE)
{
    g.RandoPalette_state = 2;
}
else
{
    g.RandoPalette_state = 0;
}
save_game_pref();
random_set_seed(Rando_SEED);
var _dl_pi = ds_list_create();
var _dl_base_hues = ds_list_create();
ds_list_add(_dl_base_hues, 255);
ds_list_add(_dl_base_hues, 18687);
ds_list_add(_dl_base_hues, 32767);
ds_list_add(_dl_base_hues, 49407);
ds_list_add(_dl_base_hues, 65535);
ds_list_add(_dl_base_hues, 65450);
ds_list_add(_dl_base_hues, 65280);
ds_list_add(_dl_base_hues, 11206400);
ds_list_add(_dl_base_hues, 16776960);
ds_list_add(_dl_base_hues, 16744448);
ds_list_add(_dl_base_hues, 16711680);
ds_list_add(_dl_base_hues, 16711782);
ds_list_add(_dl_base_hues, 16711850);
ds_list_add(_dl_base_hues, 16711935);
ds_list_add(_dl_base_hues, 8323327);
var _i = ds_list_size(_dl_base_hues) - 1;
while (_i >= 0)
{
    var _color = ds_list_find_value(_dl_base_hues, _i);
    var _val1 = colour_get_hue(_color);
    var _val2 = _val1;
    _val = _val1 + 256;
    _val += (irandom(5) * choose(1, -1));
    _val = _val % 256;
    _val2 = _val;
    ds_list_set(_dl_base_hues, _i, _val2);
    _i--;
}
ds_list_add(_dl_base_hues, -2);
ds_list_shuffle(_dl_base_hues);
var _dl_DUNGEON_AREAS = ds_list_create();
ds_list_add(_dl_DUNGEON_AREAS, "_PalcA_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcB_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcC_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcD_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcE_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcF_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcG_");
ds_list_add(_dl_DUNGEON_AREAS, "_PalcH_");
var _dl_DUNGEON_AREAS_COUNT = ds_list_size(_dl_DUNGEON_AREAS);
for (_i = 1; _i <= _dl_DUNGEON_AREAS_COUNT; _i++)
{
    var _pos1 = global.PI_BGR1;
    _pos1 -= global.PI_BGR1;
    _pos1 *= global.PAL_CHAR_PER_PAL;
    _pos1++;
    var _palette1 = get_random_palette2(ds_list_find_value(_dl_base_hues, _i));
    var _pos2 = global.PI_BGR2;
    _pos2 -= global.PI_BGR1;
    _pos2 *= global.PAL_CHAR_PER_PAL;
    _pos2++;
    var _palette2 = get_random_palette2(ds_list_find_value(_dl_base_hues, (_i + 1) % ds_list_size(_dl_base_hues)));
    var _pos = max(0, string_pos("B", global.PAL_BASE_COLOR_ORDER) - 1);
    _pos *= global.PAL_CHAR_PER_COLOR;
    _pos++;
    var _color = string_copy(_palette1, _pos, global.PAL_CHAR_PER_COLOR);
    _color = str_hex(_color);
    var _hue = colour_get_hue(_color);
    var _sat = colour_get_saturation(_color);
    var _lum = colour_get_value(_color);
    _lum = clamp(_lum, 4, 64);
    var _color1 = make_colour_hsv(_hue, _sat, _lum);
    var _pos3 = global.PI_BGR4;
    _pos3 -= global.PI_BGR1;
    _pos3 *= global.PAL_CHAR_PER_PAL;
    _pos3 += (_pos - 1);
    _pos3++;
    for (var _j = 0; _j < 256; _j++)
    {
        var _scene_name = ds_list_find_value(_dl_DUNGEON_AREAS, _i - 1) + hex_str(_j);
        if (is_undefined(ds_map_find_value(g.dm_rm, _scene_name + "_Rm" + "_Num" + "_Game")))
        {
            continue;
        }
        var _file_name1 = ds_map_find_value(g.dm_rm, _scene_name + "_FileName" + "_Quest" + "01");
        var _file_name2 = ds_map_find_value(g.dm_rm, _scene_name + "_FileName" + "_Quest" + "02");
        if (is_undefined(_file_name1))
        {
            continue;
        }
        var _file_name;
        if (QUEST_NUM == 2 && !is_undefined(_file_name2))
        {
            _file_name = _file_name2;
        }
        else
        {
            _file_name = _file_name1;
        }
        var _palette = ds_map_find_value(p.dm_scene_palette, _file_name + "_BGR");
        if (is_undefined(_palette))
        {
            continue;
        }
        _palette = strReplaceAt(_palette, _pos1, string_length(_palette1), _palette1);
        _palette = strReplaceAt(_palette, _pos2, string_length(_palette2), _palette2);
        _palette = strReplaceAt(_palette, _pos3, global.PAL_CHAR_PER_COLOR, color_str(_color1));
        ds_map_set(dm_save_data, "_Palette_Rando" + _scene_name, _palette);
    }
}
var _dl_protected_pi = ds_list_create();
var _AREA_COUNT = ds_list_size(g.dl_AREA_NAME);
for (_i = 0; _i < _AREA_COUNT; _i++)
{
    _area = ds_list_find_value(g.dl_AREA_NAME, _i);
    if (ds_list_find_index(_dl_DUNGEON_AREAS, _area) != -1)
    {
        continue;
    }
    for (var _j = 0; _j < 256; _j++)
    {
        var _scene_name = _area + hex_str(_j);
        var _file_name1 = ds_map_find_value(g.dm_rm, _scene_name + "_FileName" + "_Quest" + "01");
        var _file_name2 = ds_map_find_value(g.dm_rm, _scene_name + "_FileName" + "_Quest" + "02");
        if (is_undefined(_file_name1))
        {
            continue;
        }
        var _file_name;
        if (QUEST_NUM == 2 && !is_undefined(_file_name2))
        {
            _file_name = _file_name2;
        }
        else
        {
            _file_name = _file_name1;
        }
        var _palette = ds_map_find_value(p.dm_scene_palette, _file_name + "_BGR");
        if (is_undefined(_palette))
        {
            continue;
        }
        _datakey1 = _file_name + "_Layer";
        var _layer_data_num = 1;
        ds_list_clear(_dl_protected_pi);
        while (1)
        {
            var _layer_name = ds_map_find_value(global.dm_tile_layer_data, _datakey1 + hex_str(_layer_data_num++) + "_Name");
            if (is_undefined(_layer_name))
            {
                break;
            }
            if (string_pos("LIQUID", _layer_name) || string_pos("BURNABLE", _layer_name))
            {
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
                    _val = string_copy(_layer_name, _pos + 4, 2);
                    _val = str_hex(_val);
                    switch (_val)
                    {
                        case 1:
                            ds_list_add(_dl_protected_pi, global.PI_BGR1);
                            break;
                        case 2:
                            ds_list_add(_dl_protected_pi, global.PI_BGR2);
                            break;
                        case 3:
                            ds_list_add(_dl_protected_pi, global.PI_BGR3);
                            break;
                        case 4:
                            ds_list_add(_dl_protected_pi, global.PI_BGR4);
                            break;
                        case 5:
                            ds_list_add(_dl_protected_pi, global.PI_BGR5);
                            break;
                    }
                }
            }
        }
        _layer_data_num = 1;
        ds_list_clear(_dl_pi);
        while (1)
        {
            var _layer_name = ds_map_find_value(global.dm_tile_layer_data, _datakey1 + hex_str(_layer_data_num++) + "_Name");
            if (is_undefined(_layer_name))
            {
                break;
            }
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
                _val = string_copy(_layer_name, _pos + 4, 2);
                _val = str_hex(_val);
                var _pi;
                switch (_val)
                {
                    default:
                        _pi = global.PI_BGR1;
                        break;
                    case 2:
                        _pi = global.PI_BGR2;
                        break;
                    case 3:
                        _pi = global.PI_BGR3;
                        break;
                    case 4:
                        _pi = global.PI_BGR4;
                        break;
                    case 5:
                        _pi = global.PI_BGR5;
                        break;
                }
                if (ds_list_find_index(_dl_pi, _pi) == -1 && ds_list_find_index(_dl_protected_pi, _pi) == -1)
                {
                    ds_list_add(_dl_pi, _pi);
                    if (ds_list_size(_dl_pi) >= val(ds_map_find_value(global.dm_pi, "BGR_Count")))
                    {
                        break;
                    }
                }
            }
        }
        if (ds_list_size(_dl_pi))
        {
            ds_list_shuffle(_dl_pi);
            var _count = 1;
            _count += !irandom(15);
            _count = min(_count, ds_list_size(_dl_pi));
            for (var _k = 0; _k < _count; _k++)
            {
                var _pos = ds_list_find_value(_dl_pi, _k);
                _pos -= global.PI_BGR1;
                _pos *= global.PAL_CHAR_PER_PAL;
                _pos++;
                var _palette1 = get_random_palette2(-1);
                ds_map_set(dm_save_data, "_Palette_Rando" + _scene_name, strReplaceAt(_palette, _pos, string_length(_palette1), _palette1));
            }
        }
    }
}
ds_list_destroy(_dl_protected_pi);
_dl_protected_pi = undefined;
var _CHANCE1 = 39;
var _CHANCE2 = 1;
var _COLOR_pc_skin = string_copy(p.PAL_PC_1, (global.PAL_CHAR_PER_COLOR * 0) + 1, global.PAL_CHAR_PER_COLOR);
var _COLOR_pc_outline = string_copy(p.PAL_PC_1, (global.PAL_CHAR_PER_COLOR * 2) + 1, global.PAL_CHAR_PER_COLOR);
var _COLOR_cucco_legs = string_copy(p.PAL_CUC1, (global.PAL_CHAR_PER_COLOR * 0) + 1, global.PAL_CHAR_PER_COLOR);
var _COLOR_cucco_body = string_copy(p.PAL_CUC1, (global.PAL_CHAR_PER_COLOR * 1) + 1, global.PAL_CHAR_PER_COLOR);
var _dl_tunic_colors = ds_list_create();
ds_list_add(_dl_tunic_colors, p.C_WHT2, p.C_GRY4, p.C_BLK1);
ds_list_add(_dl_tunic_colors, p.C_BLU2, p.C_BLU3, p.C_BLU4);
ds_list_add(_dl_tunic_colors, p.C_VLT2, p.C_VLT3, p.C_VLT4);
ds_list_add(_dl_tunic_colors, p.C_PUR2, p.C_PUR3, p.C_PUR4);
ds_list_add(_dl_tunic_colors, p.C_MGN2, p.C_MGN3, p.C_MGN4);
ds_list_add(_dl_tunic_colors, p.C_PNK2, p.C_PNK3, p.C_PNK4);
ds_list_add(_dl_tunic_colors, p.C_RED2, p.C_RED3, p.C_RED4);
ds_list_add(_dl_tunic_colors, p.C_ORG2, p.C_ORG3, p.C_ORG4);
ds_list_add(_dl_tunic_colors, p.C_YLW2, p.C_YLW3, p.C_YLW4);
ds_list_add(_dl_tunic_colors, choose(p.C_YGR2, p.C_GRN2, p.C_GRB2), choose(p.C_YGR3, p.C_GRN3, p.C_GRB3), choose(p.C_YGR4, p.C_GRN4, p.C_GRB4));
ds_list_add(_dl_tunic_colors, p.C_CYN2, p.C_CYN3, p.C_CYN4);
var _dl_bright_colors = ds_list_create();
ds_list_add(_dl_bright_colors, p.C_BLU1, p.C_VLT1, p.C_PUR1, p.C_MGN1, p.C_PNK1, p.C_RED1, p.C_ORG1, p.C_YLW1, p.C_YGR1, p.C_GRN1, p.C_GRB1, p.C_CYN1);
ds_list_shuffle(_dl_bright_colors);
ds_list_add(_dl_tunic_colors, ds_list_find_value(_dl_bright_colors, 0), ds_list_find_value(_dl_bright_colors, 1), ds_list_find_value(_dl_bright_colors, 2), ds_list_find_value(_dl_bright_colors, 3));
ds_list_shuffle(_dl_tunic_colors);
_i = 0;
var _val = build_pal(_COLOR_pc_skin, ds_list_find_value(_dl_tunic_colors, _i++), _COLOR_pc_outline, p.C_BLK1, -2, -2, -2, -2);
_val += build_pal(_COLOR_pc_skin, ds_list_find_value(_dl_tunic_colors, _i++), _COLOR_pc_outline, p.C_BLK1, -2, -2, -2, -2);
_val += build_pal(_COLOR_pc_skin, ds_list_find_value(_dl_tunic_colors, _i++), _COLOR_pc_outline, p.C_BLK1, -2, -2, -2, -2);
ds_map_set(dm_save_data, "_Palette_PC01", _val);
_val = build_pal(_COLOR_cucco_legs, _COLOR_cucco_body, ds_list_find_value(_dl_tunic_colors, _i++), p.C_BLK1, -2, -2, -2, -2);
_val += build_pal(_COLOR_cucco_legs, _COLOR_cucco_body, ds_list_find_value(_dl_tunic_colors, _i++), p.C_BLK1, -2, -2, -2, -2);
_val += build_pal(_COLOR_cucco_legs, _COLOR_cucco_body, ds_list_find_value(_dl_tunic_colors, _i++), p.C_BLK1, -2, -2, -2, -2);
ds_map_set(dm_save_data, "_Palette_Cucco01", _val);
ds_list_destroy(_dl_base_hues);
_dl_base_hues = undefined;
ds_list_destroy(_dl_pi);
_dl_pi = undefined;
ds_list_destroy(_dl_tunic_colors);
_dl_tunic_colors = undefined;
ds_list_destroy(_dl_bright_colors);
_dl_bright_colors = undefined;
ds_list_destroy(_dl_DUNGEON_AREAS);
_dl_DUNGEON_AREAS = undefined;
