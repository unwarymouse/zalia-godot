var _arg = 0;
var _RM_NAME = argument[_arg++];
var _MUSIC = argument[_arg++];
var _TILE_FILE = undefined;
var _AREA = string_copy(_RM_NAME, 1, string_length("_WestA_"));
var _RM_NUM = string_copy(_RM_NAME, string_length("_WestA_") + 1, (string_length("_WestA_") + 2) - string_length("_WestA_"));
_RM_NUM = str_hex(_RM_NUM);
var _IS_DUNGEON = !is_undefined(ds_map_find_value(g.dm_dungeon, "_Dungeon" + _AREA + "_Name"));
if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_Rm" + "_Num" + "_Game")))
{
    var _datakey = _AREA + "_Rm" + "_Count";
    ds_map_set(g.dm_rm, _datakey, val(ds_map_find_value(g.dm_rm, _datakey)) + 1);
    var _count = ds_map_find_value(g.dm_rm, _datakey);
    ds_map_set(g.dm_rm, _AREA + "_Rm" + hex_str(_count) + "_ID", _RM_NUM);
    ds_map_set(g.dm_rm, _RM_NAME + "_Rm" + "_Num" + "_Area", _count);
    _datakey = "_Rm_Count";
    ds_map_set(g.dm_rm, _datakey, val(ds_map_find_value(g.dm_rm, _datakey)) + 1);
    _count = ds_map_find_value(g.dm_rm, _datakey);
    ds_map_set(g.dm_rm, "_Rm" + hex_str(_count) + "_ID", _RM_NUM);
    ds_map_set(g.dm_rm, _RM_NAME + "_Rm" + "_Num" + "_Game", _count);
}
town_num = 0;
town_name = "undefined";
dungeon_num = 0;
dungeon_name = "undefined";
if (_IS_DUNGEON)
{
    switch (_AREA)
    {
        case "_PalcA_":
            dungeon_num = 1;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "PARAPA PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_PRPA1);
            }
            break;
        case "_PalcB_":
            dungeon_num = 2;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "MIDORO PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_MDRO1);
            }
            break;
        case "_PalcC_":
            dungeon_num = 3;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "ISLAND PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_ISLD1);
            }
            break;
        case "_PalcD_":
            dungeon_num = 4;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "MAZE ISLAND PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_MAZE1);
            }
            break;
        case "_PalcE_":
            dungeon_num = 5;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "PALACE ON THE SEA");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_POTS1);
            }
            break;
        case "_PalcF_":
            dungeon_num = 6;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "3-EYE ROCK PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_THRE1);
            }
            break;
        case "_PalcG_":
            dungeon_num = 7;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "GREAT PALACE");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_GRET1);
            }
            break;
        case "_PalcH_":
            dungeon_num = 8;
            dungeon_name = val(ds_map_find_value(g.dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name"), "undefined");
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num", dungeon_num);
            ds_map_set(g.dm_rm, _RM_NAME + "_Dungeon" + "_Name", dungeon_name);
            ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", "DRAGMIRE TOWER");
            if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
            {
                ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_DNGN_DRAG1);
            }
            break;
    }
}
else
{
    var _i = _arg;
    while (_i < argument_count)
    {
        var _val = argument[_i++];
        var _datakey = "_Town";
        if (is_string(_val) && string_pos(_datakey, _val))
        {
            var _len = string_length(_datakey);
            var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
            var _val2 = val(ds_map_find_value(g.dm_town, "_Town_Num" + _val1));
            if (_val2)
            {
                town_name = _val1;
                town_num = _val2;
                ds_map_set(g.dm_rm, _RM_NAME + "_Town" + "_Name", town_name);
                ds_map_set(g.dm_rm, _RM_NAME + "_Town" + "_Num", town_num);
                if (is_undefined(ds_map_find_value(g.dm_rm, _RM_NAME + "_OWRC")))
                {
                    switch (town_name)
                    {
                        default:
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", 32896);
                            break;
                        case "_Rauru":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_RAUR1);
                            break;
                        case "_Ruto":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_RUTO1);
                            break;
                        case "_Saria":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_SARI1);
                            break;
                        case "_Mido":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_MIDO1);
                            break;
                        case "_Nabooru":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_NABO1);
                            break;
                        case "_Darunia":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_DARU1);
                            break;
                        case "_New_Kasuto":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_NEWK1);
                            break;
                        case "_Old_Kasuto":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_OLDK1);
                            break;
                        case "_Bulblin":
                            ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", g.OWRC_TOWN_BULB1);
                            break;
                    }
                }
                switch (town_name)
                {
                    case "_Rauru":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "RAURU"));
                        break;
                    case "_Ruto":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "RUTO"));
                        break;
                    case "_Saria":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "SARIA"));
                        break;
                    case "_Mido":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "MIDO"));
                        break;
                    case "_Nabooru":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "NABOORU"));
                        break;
                    case "_Darunia":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "DARUNIA"));
                        break;
                    case "_New_Kasuto":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "NEW KASUTO"));
                        break;
                    case "_Old_Kasuto":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "KASUTO"));
                        break;
                    case "_Bulblin":
                        ds_map_set(g.dm_rm, _RM_NAME + "_Map_Area_Name", val(ds_map_find_value(g.dm_town, town_name + "_Map_Area_Name"), "BULBLIN"));
                        break;
                }
                break;
            }
        }
    }
}
ds_map_set(g.dm_rm, _RM_NAME + "_BackgroundColor", p.C_BLK1);
ds_map_set(g.dm_rm, _RM_NAME + "_View" + "_Data", 1);
ds_map_set(g.dm_rm, _RM_NAME + "_show_ow_pos", 1);
while (_arg < argument_count)
{
    var _val = argument[_arg++];
    var _datakey = "_Tile";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _TILE_FILE = _val1;
        continue;
    }
    _datakey = "_Color";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_BackgroundColor", _val1);
        continue;
    }
    _datakey = "_View";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_View" + "_Data", _val1);
        continue;
    }
    _datakey = "_ow_axis";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_ow_axis", _val1);
        continue;
    }
    _datakey = "_show_ow_pos";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_show_ow_pos", _val1);
        continue;
    }
    _datakey = "_OWRC";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_OWRC", _val1);
        continue;
    }
    _datakey = "_Dark";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_DarkRoom", _val1);
        continue;
    }
    _datakey = "_Encounter";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        _val1 = str_hex(_val1);
        ds_map_set(g.dm_rm, _RM_NAME + "_Enc_Type", _val1);
        continue;
    }
    _datakey = "_Map_Area_Name";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        var _len = string_length(_datakey);
        var _val1 = string_copy(_val, _len + 1, string_length(_val) - _len);
        ds_map_set(g.dm_rm, _RM_NAME + _datakey, _val1);
        continue;
    }
    _datakey = "_SceneMusicThemeException01";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        ds_map_set(dm_audio, _datakey + _RM_NAME, 1);
        with (Audio)
        {
            ds_map_set(dm, _datakey + _RM_NAME, 1);
        }
        continue;
    }
    _datakey = "_EnemyRandoOmit";
    if (is_string(_val) && string_pos(_datakey, _val))
    {
        ds_map_set(g.dm_rm, _RM_NAME + _datakey, 1);
        continue;
    }
}
if (_MUSIC != -1)
{
    if (string_pos("_Dungeon", _MUSIC))
    {
        var _val = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Dungeon" + "_Num"), 1);
        _MUSIC = "_Dungeon" + hex_str(_val);
    }
    ds_map_set(g.dm_rm, _RM_NAME + "_Music", _MUSIC);
}
if (!is_undefined(_TILE_FILE))
{
    set_rm_data_1a(_RM_NAME, _TILE_FILE);
}
if (!rm_w)
{
    rm_w = 256;
}
if (!rm_h)
{
    rm_h = 256;
}
rm_w_ = rm_w >> 1;
rm_h_ = rm_h >> 1;
rm_num = _RM_NUM;
rm_num_ = hex_str(rm_num);
rm_name = _AREA + rm_num_;
rm = rm_name;
pages_x = rm_w >> 8;
pages_y = rm_h >> 8;
pages = pages_x * pages_y;
clms0 = rm_w >> 3;
clms1 = clms0 + CLMS0;
clm0 = clms0 - 32;
clm1 = clms0 >> 1;
clm2 = clms0 + 1;
clmA = clms0 - 4;
clmt0 = clms0 - CLMT0;
rows0 = rm_h >> 3;
rows1 = rows0 + ROWS0;
row0 = rows0 - 32;
row1 = rows0 >> 1;
row2 = row0 + 24;
row_e0 = row0 - 15;
row_e1 = row0 + 5;
row_e2 = row0 + 31;
row_e3 = row0 + 27;
row_e4 = row0 + 2;
row_e5 = row0 + 20;
x0 = rm_w_;
xt0 = DIST1;
xt1 = rm_w - DIST1;
y0 = row0 << 3;
y2 = row2 << 3;
exit_name_m0 = _RM_NAME + "00";
exit_name_m1 = _RM_NAME + "01";
exit_name_m2 = _RM_NAME + "02";
exit_name_m3 = _RM_NAME + "03";
exit_name_r0 = _RM_NAME + "10";
exit_name_r1 = _RM_NAME + "11";
exit_name_r2 = _RM_NAME + "12";
exit_name_r3 = _RM_NAME + "13";
exit_name_l0 = _RM_NAME + "20";
exit_name_l1 = _RM_NAME + "21";
exit_name_l2 = _RM_NAME + "22";
exit_name_l3 = _RM_NAME + "23";
exit_name_d0 = _RM_NAME + "40";
exit_name_d1 = _RM_NAME + "41";
exit_name_d2 = _RM_NAME + "42";
exit_name_d3 = _RM_NAME + "43";
exit_name_u0 = _RM_NAME + "80";
exit_name_u1 = _RM_NAME + "81";
exit_name_u2 = _RM_NAME + "82";
exit_name_u3 = _RM_NAME + "83";
ds_list_clear(dl_exit);
