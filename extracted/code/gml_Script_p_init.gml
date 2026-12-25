show_debug_message("p_init()");
var _adj = 0;
var _base_color_order = "";
var _ci1 = "";
var _ci2 = "";
var _ci3 = "";
var _ci4 = "";
var _dl = ds_list_create();
dm = ds_map_create();
dm_pal_data = ds_map_create();
dl_PAL_POS = ds_list_create();
dm_scene_palette = ds_map_create();
dl_BASE_COLORS = ds_list_create();
depth = -282;
C_WHT0 = 16777215;
C_WHT0_ = color_str(C_WHT0);
ds_list_add(dl_BASE_COLORS, C_WHT0);
_base_color_order += "W";
C_RED0 = 255;
C_RED0_ = color_str(C_RED0);
ds_list_add(dl_BASE_COLORS, C_RED0);
_base_color_order += "R";
C_BLU0 = 16711680;
C_BLU0_ = color_str(C_BLU0);
ds_list_add(dl_BASE_COLORS, C_BLU0);
_base_color_order += "B";
C_GRN0 = 65280;
C_GRN0_ = color_str(C_GRN0);
ds_list_add(dl_BASE_COLORS, C_GRN0);
_base_color_order += "G";
C_YLW0 = 65535;
C_YLW0_ = color_str(C_YLW0);
ds_list_add(dl_BASE_COLORS, C_YLW0);
_base_color_order += "Y";
C_MGN0 = 16711935;
C_MGN0_ = color_str(C_MGN0);
ds_list_add(dl_BASE_COLORS, C_MGN0);
_base_color_order += "M";
C_BLK0 = 0;
C_BLK0_ = color_str(C_BLK0);
ds_list_add(dl_BASE_COLORS, C_BLK0);
_base_color_order += "K";
C_CYN0 = 16776960;
C_CYN0_ = color_str(C_CYN0);
ds_list_add(dl_BASE_COLORS, C_CYN0);
_base_color_order += "C";
C_ERR0 = C_YLW0;
global.C_ALPHA0 = 8355711;
C_BLK1 = 65793;
C_WHT1 = 16579836;
C_WHT2 = 15856369;
C_GRY1 = 12369084;
C_GRY2 = 10987943;
C_GRY3 = 7631988;
C_GRY4 = 4079166;
C_BLU1 = 16573608;
C_BLU2 = 16563260;
C_BLU3 = 15495168;
C_BLU4 = 11010048;
C_VLT1 = 16569540;
C_VLT2 = 16553052;
C_VLT3 = 15480864;
C_VLT4 = 9181220;
C_PUR1 = 15842012;
C_PUR2 = 16550092;
C_PUR3 = 15728768;
C_PUR4 = 10223684;
C_MGN1 = 16565500;
C_MGN2 = 16546036;
C_MGN3 = 11343288;
C_MGN4 = 7602316;
C_PNK1 = 14464753;
C_PNK2 = 11826428;
C_PNK3 = 5767396;
C_PNK4 = 1048744;
C_RED1 = 11582716;
C_RED2 = 6321404;
C_RED3 = 10456;
C_RED4 = 164;
C_ORG1 = 11065596;
C_ORG2 = 3709180;
C_ORG3 = 806088;
C_ORG4 = 2172;
C_YLW1 = 8248020;
C_YLW2 = 3980528;
C_YLW3 = 28808;
C_YLW4 = 11328;
C_YGR1 = 10550496;
C_YGR2 = 1101952;
C_YGR3 = 37888;
C_YGR4 = 17408;
C_GRN1 = 9889967;
C_GRN2 = 4774988;
C_GRN3 = 43008;
C_GRN4 = 20480;
C_GRB1 = 12380318;
C_GRB2 = 7394362;
C_GRB3 = 2784000;
C_GRB4 = 15872;
C_CYN1 = 15793308;
C_CYN2 = 14215168;
C_CYN3 = 8945664;
C_CYN4 = 6044696;
global.palette_image_IS_SURFACE = 0;
global.palette_image = -1;
global.PAL_BASE_COLOR_ORDER = _base_color_order;
global.COLORS_PER_PALETTE = string_length(global.PAL_BASE_COLOR_ORDER);
global.PAL_CHAR_PER_COLOR = 6;
global.PAL_CHAR_PER_PAL = global.COLORS_PER_PALETTE * global.PAL_CHAR_PER_COLOR;
global.dm_pi = ds_map_create();
var _datakey1 = "_Palette_Index";
var _palette_index = -1;
var _datakey = "BASE";
ds_map_set(global.dm_pi, _datakey + _datakey1, ++_palette_index);
global.PI_BASE = _palette_index;
_datakey = "GUI";
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_GUI1 = val(ds_map_find_value(global.dm_pi, _datakey + "1" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_GUI2 = val(ds_map_find_value(global.dm_pi, _datakey + "2" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_GUI3 = val(ds_map_find_value(global.dm_pi, _datakey + "3" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_GUI4 = val(ds_map_find_value(global.dm_pi, _datakey + "4" + _datakey1), -1);
_datakey = "PC";
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_PC1 = val(ds_map_find_value(global.dm_pi, _datakey + "1" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_PC2 = val(ds_map_find_value(global.dm_pi, _datakey + "2" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_PC3 = val(ds_map_find_value(global.dm_pi, _datakey + "3" + _datakey1), -1);
_datakey = "DISGUISE_PC";
ds_map_set(global.dm_pi, _datakey + _datakey1, ++_palette_index);
global.PI_DISGUISE_PC = val(ds_map_find_value(global.dm_pi, _datakey + _datakey1), -1);
_datakey = "SPELL_PC";
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_SPELL_PC1 = val(ds_map_find_value(global.dm_pi, _datakey + "1" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_SPELL_PC2 = val(ds_map_find_value(global.dm_pi, _datakey + "2" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_SPELL_PC3 = val(ds_map_find_value(global.dm_pi, _datakey + "3" + _datakey1), -1);
_datakey = "CUCCO";
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_CUCCO1 = val(ds_map_find_value(global.dm_pi, _datakey + "1" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_CUCCO2 = val(ds_map_find_value(global.dm_pi, _datakey + "2" + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", val(ds_map_find_value(global.dm_pi, _datakey + "_Count")) + 1);
ds_map_set(global.dm_pi, _datakey + string(val(ds_map_find_value(global.dm_pi, _datakey + "_Count"))) + _datakey1, ++_palette_index);
global.PI_CUCCO3 = val(ds_map_find_value(global.dm_pi, _datakey + "3" + _datakey1), -1);
_datakey = "DISGUISE_CUCCO";
ds_map_set(global.dm_pi, _datakey + _datakey1, ++_palette_index);
global.PI_DISGUISE_CUCCO = val(ds_map_find_value(global.dm_pi, _datakey + _datakey1), -1);
_datakey = "BGR";
var _count0 = 0;
ds_map_set(global.dm_pi, _datakey + "_Count", ++_count0);
ds_map_set(global.dm_pi, _datakey + string(_count0) + _datakey1, ++_palette_index);
global.PI_BGR1 = val(ds_map_find_value(global.dm_pi, _datakey + string(_count0) + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", ++_count0);
ds_map_set(global.dm_pi, _datakey + string(_count0) + _datakey1, ++_palette_index);
global.PI_BGR2 = val(ds_map_find_value(global.dm_pi, _datakey + string(_count0) + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", ++_count0);
ds_map_set(global.dm_pi, _datakey + string(_count0) + _datakey1, ++_palette_index);
global.PI_BGR3 = val(ds_map_find_value(global.dm_pi, _datakey + string(_count0) + _datakey1), -1);
ds_map_set(global.dm_pi, _datakey + "_Count", ++_count0);
ds_map_set(global.dm_pi, _datakey + string(_count0) + _datakey1, ++_palette_index);
global.PI_BGR4 = val(ds_map_find_value(global.dm_pi, _datakey + string(_count0) + _datakey1), -1);
global.PI_BGR5 = val(ds_map_find_value(global.dm_pi, _datakey + string(_count0 + 1) + _datakey1), -1);
_count0 = 0;
ds_map_set(global.dm_pi, "MOB_Count", ++_count0);
ds_map_set(global.dm_pi, "MOB_ORG" + _datakey1, ++_palette_index);
global.PI_MOB_ORG = val(ds_map_find_value(global.dm_pi, "MOB_ORG" + _datakey1), -1);
ds_map_set(global.dm_pi, "MOB_Count", ++_count0);
ds_map_set(global.dm_pi, "MOB_RED" + _datakey1, ++_palette_index);
global.PI_MOB_RED = val(ds_map_find_value(global.dm_pi, "MOB_RED" + _datakey1), -1);
ds_map_set(global.dm_pi, "MOB_Count", ++_count0);
ds_map_set(global.dm_pi, "MOB_BLU" + _datakey1, ++_palette_index);
global.PI_MOB_BLU = val(ds_map_find_value(global.dm_pi, "MOB_BLU" + _datakey1), -1);
ds_map_set(global.dm_pi, "MOB_Count", ++_count0);
ds_map_set(global.dm_pi, "MOB_PUR" + _datakey1, ++_palette_index);
global.PI_MOB_PUR = val(ds_map_find_value(global.dm_pi, "MOB_PUR" + _datakey1), -1);
global.PI_MOB_A = val(ds_map_find_value(global.dm_pi, "MOB_A" + _datakey1), -1);
PAL_PER_SET = _palette_index + 1;
global.PI_DARKLONK = global.PI_GUI2;
global.PI_CLOUD_1 = global.PI_BGR4;
global.FIRE_PI_SYSTEM_VER = 1;
switch (global.FIRE_PI_SYSTEM_VER)
{
    default:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_ORG;
        break;
    case 2:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_ORG;
        break;
    case 3:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_ORG;
        break;
    case 4:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_RED;
        break;
    case 5:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_RED;
        break;
    case 6:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_RED;
        break;
    case 7:
        global.PI_FIRE_HOSTILE1 = global.PI_MOB_RED;
        break;
}
PAL_SETS_PER_SCENE = 2;
PAL_PER_SCENE = PAL_PER_SET * PAL_SETS_PER_SCENE;
COL_PER_SET = PAL_PER_SET * global.COLORS_PER_PALETTE;
COL_PER_SCENE = PAL_PER_SCENE * global.COLORS_PER_PALETTE;
global.PAL_CHAR_PER_SET = COL_PER_SET * global.PAL_CHAR_PER_COLOR;
global.PAL_CHAR_PER_SCENE = COL_PER_SCENE * global.PAL_CHAR_PER_COLOR;
SET_IDX_LIT = 0;
SET_IDX_DRK = 1;
PI_LAST_LIT = ((SET_IDX_LIT + 1) * PAL_PER_SET) - 1;
PI_LAST_DRK = ((SET_IDX_DRK + 1) * PAL_PER_SET) - 1;
PI_LAST = (PAL_SETS_PER_SCENE * PAL_PER_SET) - 1;
PI_PERMUT_BASE = PI_LAST + 1;
PI_LIT1 = SET_IDX_LIT * PAL_PER_SET;
PI_DRK1 = SET_IDX_DRK * PAL_PER_SET;
PI_ERR0 = global.PI_BASE;
global.palette_image_W = PAL_PER_SCENE;
global.palette_image_H = global.COLORS_PER_PALETTE;
global.palette_image_w = global.palette_image_W;
global.palette_image_h = global.palette_image_H;
for (_i = 0; _i < PAL_PER_SET; _i++)
{
    ds_map_set(global.dm_pi, hex_str(_i) + "_Dark" + "1", PI_DRK1 + _i);
}
var _dk_Palette_Position = "_Palette_Position";
for (_i = 0; _i < PAL_PER_SCENE; _i++)
{
    var _val = get_pal_pos(_i + 1);
    ds_list_add(dl_PAL_POS, _val);
    ds_map_set(dm_pal_data, hex_str(_i + 1) + _dk_Palette_Position, _val);
}
ds_map_set(g.dm_ITEM, hex_str(8388608) + "_pal_idx", global.PI_MOB_ORG);
ds_map_set(g.dm_ITEM, hex_str(16777216) + "_pal_idx", global.PI_MOB_ORG);
ds_map_set(g.dm_ITEM, hex_str(2097152) + "_pal_idx", global.PI_MOB_RED);
ds_map_set(g.dm_ITEM, hex_str(4294967296) + "_pal_idx", global.PI_MOB_ORG);
if (g.mod_MedicinePlantItem)
{
    ds_map_set(g.dm_ITEM, hex_str(524288) + "_pal_idx", global.PI_MOB_ORG);
}
else
{
    ds_map_set(g.dm_ITEM, hex_str(524288) + "_pal_idx", global.PI_MOB_BLU);
}
dl_COLOR = ds_list_create();
repeat (256)
{
    ds_list_add(dl_COLOR, C_ERR0);
}
var _a = -1;
ds_list_set(dl_COLOR, ++_a, C_GRY3);
ds_list_set(dl_COLOR, ++_a, C_VLT4);
ds_list_set(dl_COLOR, ++_a, C_BLU4);
ds_list_set(dl_COLOR, ++_a, C_PUR4);
ds_list_set(dl_COLOR, ++_a, C_MGN4);
ds_list_set(dl_COLOR, ++_a, C_PNK4);
ds_list_set(dl_COLOR, ++_a, C_RED4);
ds_list_set(dl_COLOR, ++_a, C_ORG4);
ds_list_set(dl_COLOR, ++_a, C_YLW4);
ds_list_set(dl_COLOR, ++_a, C_YGR4);
ds_list_set(dl_COLOR, ++_a, C_GRN4);
ds_list_set(dl_COLOR, ++_a, C_GRB4);
ds_list_set(dl_COLOR, ++_a, C_CYN4);
ds_list_set(dl_COLOR, ++_a, C_BLK1);
_a = (_a & 240) + 15;
ds_list_set(dl_COLOR, ++_a, C_GRY1);
ds_list_set(dl_COLOR, ++_a, C_BLU3);
ds_list_set(dl_COLOR, ++_a, C_VLT3);
ds_list_set(dl_COLOR, ++_a, C_PUR3);
ds_list_set(dl_COLOR, ++_a, C_MGN3);
ds_list_set(dl_COLOR, ++_a, C_PNK3);
ds_list_set(dl_COLOR, ++_a, C_RED3);
ds_list_set(dl_COLOR, ++_a, C_ORG3);
ds_list_set(dl_COLOR, ++_a, C_YLW3);
ds_list_set(dl_COLOR, ++_a, C_YGR3);
ds_list_set(dl_COLOR, ++_a, C_GRN3);
ds_list_set(dl_COLOR, ++_a, C_GRB3);
ds_list_set(dl_COLOR, ++_a, C_CYN3);
ds_list_set(dl_COLOR, ++_a, C_BLK1);
_a = (_a & 240) + 15;
ds_list_set(dl_COLOR, ++_a, C_WHT2);
ds_list_set(dl_COLOR, ++_a, C_BLU2);
ds_list_set(dl_COLOR, ++_a, C_VLT2);
ds_list_set(dl_COLOR, ++_a, C_PUR2);
ds_list_set(dl_COLOR, ++_a, C_MGN2);
ds_list_set(dl_COLOR, ++_a, C_PNK2);
ds_list_set(dl_COLOR, ++_a, C_RED2);
ds_list_set(dl_COLOR, ++_a, C_ORG2);
ds_list_set(dl_COLOR, ++_a, C_YLW2);
ds_list_set(dl_COLOR, ++_a, C_YGR2);
ds_list_set(dl_COLOR, ++_a, C_GRN2);
ds_list_set(dl_COLOR, ++_a, C_GRB2);
ds_list_set(dl_COLOR, ++_a, C_CYN2);
ds_list_set(dl_COLOR, ++_a, C_GRY4);
_a = (_a & 240) + 15;
ds_list_set(dl_COLOR, ++_a, C_WHT1);
ds_list_set(dl_COLOR, ++_a, C_BLU1);
ds_list_set(dl_COLOR, ++_a, C_VLT1);
ds_list_set(dl_COLOR, ++_a, C_PUR1);
ds_list_set(dl_COLOR, ++_a, C_MGN1);
ds_list_set(dl_COLOR, ++_a, C_PNK1);
ds_list_set(dl_COLOR, ++_a, C_RED1);
ds_list_set(dl_COLOR, ++_a, C_ORG1);
ds_list_set(dl_COLOR, ++_a, C_YLW1);
ds_list_set(dl_COLOR, ++_a, C_YGR1);
ds_list_set(dl_COLOR, ++_a, C_GRN1);
ds_list_set(dl_COLOR, ++_a, C_GRB1);
ds_list_set(dl_COLOR, ++_a, C_CYN1);
ds_list_set(dl_COLOR, ++_a, C_GRY2);
_a = 240;
ds_list_set(dl_COLOR, ++_a, C_BLK0);
ds_list_set(dl_COLOR, ++_a, C_WHT0);
ds_list_set(dl_COLOR, ++_a, C_RED0);
ds_list_set(dl_COLOR, ++_a, C_GRN0);
ds_list_set(dl_COLOR, ++_a, C_BLU0);
ds_list_set(dl_COLOR, ++_a, C_MGN0);
ds_list_set(dl_COLOR, ++_a, C_CYN0);
ds_list_set(dl_COLOR, ++_a, C_YLW0);
ds_list_set(dl_COLOR, 255, C_ERR0);
global.dl_COLOR01 = ds_list_create();
ds_list_add(global.dl_COLOR01, 2828105);
ds_list_add(global.dl_COLOR01, 1048744);
ds_list_add(global.dl_COLOR01, 5767396);
ds_list_add(global.dl_COLOR01, 11826428);
ds_list_add(global.dl_COLOR01, 14464753);
ds_list_add(global.dl_COLOR01, 6102147);
ds_list_add(global.dl_COLOR01, 5514435);
ds_list_add(global.dl_COLOR01, 7884784);
ds_list_add(global.dl_COLOR01, 8487414);
ds_list_add(global.dl_COLOR01, 9480188);
ds_list_add(global.dl_COLOR01, 4266059);
ds_list_add(global.dl_COLOR01, 7602316);
ds_list_add(global.dl_COLOR01, 11343288);
ds_list_add(global.dl_COLOR01, 16546036);
ds_list_add(global.dl_COLOR01, 16565500);
ds_list_add(global.dl_COLOR01, 5520501);
ds_list_add(global.dl_COLOR01, 7293858);
ds_list_add(global.dl_COLOR01, 8349135);
ds_list_add(global.dl_COLOR01, 10060013);
ds_list_add(global.dl_COLOR01, 10331606);
ds_list_add(global.dl_COLOR01, 5249329);
ds_list_add(global.dl_COLOR01, 10223684);
ds_list_add(global.dl_COLOR01, 15728768);
ds_list_add(global.dl_COLOR01, 16550092);
ds_list_add(global.dl_COLOR01, 15842012);
ds_list_add(global.dl_COLOR01, 4139333);
ds_list_add(global.dl_COLOR01, 7683691);
ds_list_add(global.dl_COLOR01, 11099792);
ds_list_add(global.dl_COLOR01, 15959208);
ds_list_add(global.dl_COLOR01, 15576554);
ds_list_add(global.dl_COLOR01, 5249305);
ds_list_add(global.dl_COLOR01, 11010048);
ds_list_add(global.dl_COLOR01, 15480864);
ds_list_add(global.dl_COLOR01, 16553052);
ds_list_add(global.dl_COLOR01, 16569540);
ds_list_add(global.dl_COLOR01, 3088942);
ds_list_add(global.dl_COLOR01, 4601150);
ds_list_add(global.dl_COLOR01, 6640994);
ds_list_add(global.dl_COLOR01, 7105686);
ds_list_add(global.dl_COLOR01, 8033451);
ds_list_add(global.dl_COLOR01, 4924976);
ds_list_add(global.dl_COLOR01, 9181220);
ds_list_add(global.dl_COLOR01, 15495168);
ds_list_add(global.dl_COLOR01, 16563260);
ds_list_add(global.dl_COLOR01, 16573608);
ds_list_add(global.dl_COLOR01, 6442857);
ds_list_add(global.dl_COLOR01, 9072767);
ds_list_add(global.dl_COLOR01, 11709339);
ds_list_add(global.dl_COLOR01, 13688007);
ds_list_add(global.dl_COLOR01, 14543067);
ds_list_add(global.dl_COLOR01, 3680794);
ds_list_add(global.dl_COLOR01, 6044696);
ds_list_add(global.dl_COLOR01, 8945664);
ds_list_add(global.dl_COLOR01, 14215168);
ds_list_add(global.dl_COLOR01, 15793308);
ds_list_add(global.dl_COLOR01, 5452594);
ds_list_add(global.dl_COLOR01, 7817800);
ds_list_add(global.dl_COLOR01, 11822413);
ds_list_add(global.dl_COLOR01, 15113037);
ds_list_add(global.dl_COLOR01, 16765839);
ds_list_add(global.dl_COLOR01, 2765595);
ds_list_add(global.dl_COLOR01, 15872);
ds_list_add(global.dl_COLOR01, 2784000);
ds_list_add(global.dl_COLOR01, 7394362);
ds_list_add(global.dl_COLOR01, 12380318);
ds_list_add(global.dl_COLOR01, 6643211);
ds_list_add(global.dl_COLOR01, 9406987);
ds_list_add(global.dl_COLOR01, 10202894);
ds_list_add(global.dl_COLOR01, 12181808);
ds_list_add(global.dl_COLOR01, 14874767);
ds_list_add(global.dl_COLOR01, 1258003);
ds_list_add(global.dl_COLOR01, 20480);
ds_list_add(global.dl_COLOR01, 43008);
ds_list_add(global.dl_COLOR01, 4774988);
ds_list_add(global.dl_COLOR01, 9889967);
ds_list_add(global.dl_COLOR01, 3683889);
ds_list_add(global.dl_COLOR01, 4869687);
ds_list_add(global.dl_COLOR01, 6585940);
ds_list_add(global.dl_COLOR01, 8694162);
ds_list_add(global.dl_COLOR01, 9484978);
ds_list_add(global.dl_COLOR01, 2041887);
ds_list_add(global.dl_COLOR01, 17408);
ds_list_add(global.dl_COLOR01, 37888);
ds_list_add(global.dl_COLOR01, 1101952);
ds_list_add(global.dl_COLOR01, 10550496);
ds_list_add(global.dl_COLOR01, 5003798);
ds_list_add(global.dl_COLOR01, 6524963);
ds_list_add(global.dl_COLOR01, 7584798);
ds_list_add(global.dl_COLOR01, 6937489);
ds_list_add(global.dl_COLOR01, 7135181);
ds_list_add(global.dl_COLOR01, 992044);
ds_list_add(global.dl_COLOR01, 11328);
ds_list_add(global.dl_COLOR01, 28808);
ds_list_add(global.dl_COLOR01, 3980528);
ds_list_add(global.dl_COLOR01, 8248020);
ds_list_add(global.dl_COLOR01, 2375244);
ds_list_add(global.dl_COLOR01, 3368551);
ds_list_add(global.dl_COLOR01, 4696482);
ds_list_add(global.dl_COLOR01, 4972757);
ds_list_add(global.dl_COLOR01, 8847355);
ds_list_add(global.dl_COLOR01, 990774);
ds_list_add(global.dl_COLOR01, 1718110);
ds_list_add(global.dl_COLOR01, 1786977);
ds_list_add(global.dl_COLOR01, 4220037);
ds_list_add(global.dl_COLOR01, 5408433);
ds_list_add(global.dl_COLOR01, 4534394);
ds_list_add(global.dl_COLOR01, 3753374);
ds_list_add(global.dl_COLOR01, 4024525);
ds_list_add(global.dl_COLOR01, 5148902);
ds_list_add(global.dl_COLOR01, 5552635);
ds_list_add(global.dl_COLOR01, 989517);
ds_list_add(global.dl_COLOR01, 2172);
ds_list_add(global.dl_COLOR01, 806088);
ds_list_add(global.dl_COLOR01, 3709180);
ds_list_add(global.dl_COLOR01, 11065596);
ds_list_add(global.dl_COLOR01, 3417006);
ds_list_add(global.dl_COLOR01, 3881960);
ds_list_add(global.dl_COLOR01, 1928187);
ds_list_add(global.dl_COLOR01, 1549815);
ds_list_add(global.dl_COLOR01, 2867961);
ds_list_add(global.dl_COLOR01, 987994);
ds_list_add(global.dl_COLOR01, 164);
ds_list_add(global.dl_COLOR01, 10456);
ds_list_add(global.dl_COLOR01, 6321404);
ds_list_add(global.dl_COLOR01, 11582716);
ds_list_add(global.dl_COLOR01, 2565998);
ds_list_add(global.dl_COLOR01, 3225779);
ds_list_add(global.dl_COLOR01, 3559402);
ds_list_add(global.dl_COLOR01, 4881909);
ds_list_add(global.dl_COLOR01, 11586557);
ds_list_add(global.dl_COLOR01, 65793);
ds_list_add(global.dl_COLOR01, 1513239);
ds_list_add(global.dl_COLOR01, 2763306);
ds_list_add(global.dl_COLOR01, 3815994);
ds_list_add(global.dl_COLOR01, 5000268);
ds_list_add(global.dl_COLOR01, 6579300);
ds_list_add(global.dl_COLOR01, 8947848);
ds_list_add(global.dl_COLOR01, 11711154);
ds_list_add(global.dl_COLOR01, 14474460);
ds_list_add(global.dl_COLOR01, 16579836);
ColorGrid_CLMS = 10;
ColorGrid_ROWS = 14;
CI_ERR0 = 255;
CI_ERR0_ = hex_str(CI_ERR0);
CI_BLK0 = ds_list_find_index(dl_COLOR, C_BLK0);
CI_BLK0_ = hex_str(CI_BLK0);
CI_WHT0 = ds_list_find_index(dl_COLOR, C_WHT0);
CI_WHT0_ = hex_str(CI_WHT0);
CI_RED0 = ds_list_find_index(dl_COLOR, C_RED0);
CI_RED0_ = hex_str(CI_RED0);
CI_GRN0 = ds_list_find_index(dl_COLOR, C_GRN0);
CI_GRN0_ = hex_str(CI_GRN0);
CI_BLU0 = ds_list_find_index(dl_COLOR, C_BLU0);
CI_BLU0_ = hex_str(CI_BLU0);
CI_MGN0 = ds_list_find_index(dl_COLOR, C_MGN0);
CI_MGN0_ = hex_str(CI_MGN0);
CI_CYN0 = ds_list_find_index(dl_COLOR, C_CYN0);
CI_CYN0_ = hex_str(CI_CYN0);
CI_YLW0 = ds_list_find_index(dl_COLOR, C_YLW0);
CI_YLW0_ = hex_str(CI_YLW0);
CI_BLK1 = ds_list_find_index(dl_COLOR, C_BLK1);
CI_BLK1_ = hex_str(CI_BLK1);
CI_WHT1 = ds_list_find_index(dl_COLOR, C_WHT1);
CI_WHT1_ = hex_str(CI_WHT1);
CI_WHT2 = ds_list_find_index(dl_COLOR, C_WHT2);
CI_WHT2_ = hex_str(CI_WHT2);
CI_GRY1 = ds_list_find_index(dl_COLOR, C_GRY1);
CI_GRY1_ = hex_str(CI_GRY1);
CI_GRY2 = ds_list_find_index(dl_COLOR, C_GRY2);
CI_GRY2_ = hex_str(CI_GRY2);
CI_GRY3 = ds_list_find_index(dl_COLOR, C_GRY3);
CI_GRY3_ = hex_str(CI_GRY3);
CI_GRY4 = ds_list_find_index(dl_COLOR, C_GRY4);
CI_GRY4_ = hex_str(CI_GRY4);
CI_BLU1 = ds_list_find_index(dl_COLOR, C_BLU1);
CI_BLU1_ = hex_str(CI_BLU1);
CI_BLU2 = ds_list_find_index(dl_COLOR, C_BLU2);
CI_BLU2_ = hex_str(CI_BLU2);
CI_BLU3 = ds_list_find_index(dl_COLOR, C_BLU3);
CI_BLU3_ = hex_str(CI_BLU3);
CI_BLU4 = ds_list_find_index(dl_COLOR, C_BLU4);
CI_BLU4_ = hex_str(CI_BLU4);
CI_VLT1 = ds_list_find_index(dl_COLOR, C_VLT1);
CI_VLT1_ = hex_str(CI_VLT1);
CI_VLT2 = ds_list_find_index(dl_COLOR, C_VLT2);
CI_VLT2_ = hex_str(CI_VLT2);
CI_VLT3 = ds_list_find_index(dl_COLOR, C_VLT3);
CI_VLT3_ = hex_str(CI_VLT3);
CI_VLT4 = ds_list_find_index(dl_COLOR, C_VLT4);
CI_VLT4_ = hex_str(CI_VLT4);
CI_PUR1 = ds_list_find_index(dl_COLOR, C_PUR1);
CI_PUR1_ = hex_str(CI_PUR1);
CI_PUR2 = ds_list_find_index(dl_COLOR, C_PUR2);
CI_PUR2_ = hex_str(CI_PUR2);
CI_PUR3 = ds_list_find_index(dl_COLOR, C_PUR3);
CI_PUR3_ = hex_str(CI_PUR3);
CI_PUR4 = ds_list_find_index(dl_COLOR, C_PUR4);
CI_PUR4_ = hex_str(CI_PUR4);
CI_MGN1 = ds_list_find_index(dl_COLOR, C_MGN1);
CI_MGN1_ = hex_str(CI_MGN1);
CI_MGN2 = ds_list_find_index(dl_COLOR, C_MGN2);
CI_MGN2_ = hex_str(CI_MGN2);
CI_MGN3 = ds_list_find_index(dl_COLOR, C_MGN3);
CI_MGN3_ = hex_str(CI_MGN3);
CI_MGN4 = ds_list_find_index(dl_COLOR, C_MGN4);
CI_MGN4_ = hex_str(CI_MGN4);
CI_PNK1 = ds_list_find_index(dl_COLOR, C_PNK1);
CI_PNK1_ = hex_str(CI_PNK1);
CI_PNK2 = ds_list_find_index(dl_COLOR, C_PNK2);
CI_PNK2_ = hex_str(CI_PNK2);
CI_PNK3 = ds_list_find_index(dl_COLOR, C_PNK3);
CI_PNK3_ = hex_str(CI_PNK3);
CI_PNK4 = ds_list_find_index(dl_COLOR, C_PNK4);
CI_PNK4_ = hex_str(CI_PNK4);
CI_RED1 = ds_list_find_index(dl_COLOR, C_RED1);
CI_RED1_ = hex_str(CI_RED1);
CI_RED2 = ds_list_find_index(dl_COLOR, C_RED2);
CI_RED2_ = hex_str(CI_RED2);
CI_RED3 = ds_list_find_index(dl_COLOR, C_RED3);
CI_RED3_ = hex_str(CI_RED3);
CI_RED4 = ds_list_find_index(dl_COLOR, C_RED4);
CI_RED4_ = hex_str(CI_RED4);
CI_ORG1 = ds_list_find_index(dl_COLOR, C_ORG1);
CI_ORG1_ = hex_str(CI_ORG1);
CI_ORG2 = ds_list_find_index(dl_COLOR, C_ORG2);
CI_ORG2_ = hex_str(CI_ORG2);
CI_ORG3 = ds_list_find_index(dl_COLOR, C_ORG3);
CI_ORG3_ = hex_str(CI_ORG3);
CI_ORG4 = ds_list_find_index(dl_COLOR, C_ORG4);
CI_ORG4_ = hex_str(CI_ORG4);
CI_YLW1 = ds_list_find_index(dl_COLOR, C_YLW1);
CI_YLW1_ = hex_str(CI_YLW1);
CI_YLW2 = ds_list_find_index(dl_COLOR, C_YLW2);
CI_YLW2_ = hex_str(CI_YLW2);
CI_YLW3 = ds_list_find_index(dl_COLOR, C_YLW3);
CI_YLW3_ = hex_str(CI_YLW3);
CI_YLW4 = ds_list_find_index(dl_COLOR, C_YLW4);
CI_YLW4_ = hex_str(CI_YLW4);
CI_YGR1 = ds_list_find_index(dl_COLOR, C_YGR1);
CI_YGR1_ = hex_str(CI_YGR1);
CI_YGR2 = ds_list_find_index(dl_COLOR, C_YGR2);
CI_YGR2_ = hex_str(CI_YGR2);
CI_YGR3 = ds_list_find_index(dl_COLOR, C_YGR3);
CI_YGR3_ = hex_str(CI_YGR3);
CI_YGR4 = ds_list_find_index(dl_COLOR, C_YGR4);
CI_YGR4_ = hex_str(CI_YGR4);
CI_GRN1 = ds_list_find_index(dl_COLOR, C_GRN1);
CI_GRN1_ = hex_str(CI_GRN1);
CI_GRN2 = ds_list_find_index(dl_COLOR, C_GRN2);
CI_GRN2_ = hex_str(CI_GRN2);
CI_GRN3 = ds_list_find_index(dl_COLOR, C_GRN3);
CI_GRN3_ = hex_str(CI_GRN3);
CI_GRN4 = ds_list_find_index(dl_COLOR, C_GRN4);
CI_GRN4_ = hex_str(CI_GRN4);
CI_GRB1 = ds_list_find_index(dl_COLOR, C_GRB1);
CI_GRB1_ = hex_str(CI_GRB1);
CI_GRB2 = ds_list_find_index(dl_COLOR, C_GRB2);
CI_GRB2_ = hex_str(CI_GRB2);
CI_GRB3 = ds_list_find_index(dl_COLOR, C_GRB3);
CI_GRB3_ = hex_str(CI_GRB3);
CI_GRB4 = ds_list_find_index(dl_COLOR, C_GRB4);
CI_GRB4_ = hex_str(CI_GRB4);
CI_CYN1 = ds_list_find_index(dl_COLOR, C_CYN1);
CI_CYN1_ = hex_str(CI_CYN1);
CI_CYN2 = ds_list_find_index(dl_COLOR, C_CYN2);
CI_CYN2_ = hex_str(CI_CYN2);
CI_CYN3 = ds_list_find_index(dl_COLOR, C_CYN3);
CI_CYN3_ = hex_str(CI_CYN3);
CI_CYN4 = ds_list_find_index(dl_COLOR, C_CYN4);
CI_CYN4_ = hex_str(CI_CYN4);
C_SWDH = C_WHT1;
C_SWDM = C_ORG2;
C_SWDS = C_ORG4;
dl_COLORS_USED = ds_list_create();
var _count = ds_list_size(dl_COLOR);
for (_i = 0; _i < _count; _i++)
{
    var _color = ds_list_find_value(dl_COLOR, _i);
    if (_color != C_ERR0 && ds_list_find_index(dl_COLORS_USED, _color) == -1)
    {
        ds_list_add(dl_COLORS_USED, _color);
    }
}
CI_TONE_HGH = CI_WHT0;
CI_TONE_MID = CI_RED0;
CI_TONE_LOW = CI_BLU0;
dl_colors_h = ds_list_create();
dl_colors_m = ds_list_create();
dl_colors_s = ds_list_create();
ds_list_copy(_dl, global.dl_COLOR01);
var _i = ds_list_size(_dl) - 1;
while (_i >= 0)
{
    var _color = ds_list_find_value(_dl, _i);
    if (ds_list_find_index(dl_BASE_COLORS, _color) == -1)
    {
        var _brightness = get_color_brightness(_color);
        if (_brightness < 64)
        {
            ds_list_add(dl_colors_s, _color);
        }
        else if (_brightness < 128)
        {
            ds_list_add(dl_colors_m, _color);
        }
        else
        {
            ds_list_add(dl_colors_h, _color);
        }
    }
    _i--;
}
global.BackgroundColor_scene = C_BLK1;
global.BackgroundColor_at_death = -1;
dg_color_seq = ds_grid_create(0, 4);
_a = -1;
ds_grid_resize(dg_color_seq, ++_a + 1, ds_grid_height(dg_color_seq));
ds_grid_set(dg_color_seq, _a, 0, C_VLT3);
ds_grid_set(dg_color_seq, _a, 1, C_RED3);
ds_grid_set(dg_color_seq, _a, 2, C_GRN2);
ds_grid_set(dg_color_seq, _a, 3, C_RED3);
ds_grid_resize(dg_color_seq, ++_a + 1, ds_grid_height(dg_color_seq));
ds_grid_set(dg_color_seq, _a, 0, C_GRY3);
ds_grid_set(dg_color_seq, _a, 1, C_BLU4);
ds_grid_set(dg_color_seq, _a, 2, C_BLU2);
ds_grid_set(dg_color_seq, _a, 3, C_WHT1);
global.dg_pi_permuts = ds_grid_create(0, 4);
SpellFlash_DURATION1 = 32;
Flash_Pal_timer = 0;
Flash_Bgr_timer = 0;
Flash_Bgr_timer2 = 0;
SpellFlash_PC_timer = 0;
SpellFlash_GOB_timer = 0;
SpellReady_flash_timer = 0;
SpellCast_flash_timer = 0;
GameOverScreen_BGR_COLOR = C_RED3;
dl_BackgroundFlash_COLORS = ds_list_create();
ds_list_add(dl_BackgroundFlash_COLORS, C_BLK1);
ds_list_add(dl_BackgroundFlash_COLORS, C_GRY4);
ds_list_add(dl_BackgroundFlash_COLORS, C_RED3);
ds_list_add(dl_BackgroundFlash_COLORS, C_VLT3);
ds_list_add(dl_BackgroundFlash_COLORS, C_GRN2);
BackgroundFlash_setting = 2;
dg_depth_pi = ds_grid_create(g.TILE_LAYER_COUNT, 4);
dm_depth_pi = ds_map_create();
var _GROUP1_BASE = 128;
var _GROUP2_BASE = _GROUP1_BASE;
_GROUP2_BASE += (16 * (val(ds_map_find_value(global.dm_pi, "BGR_Count")) - 1));
_GROUP2_BASE += 48;
var _depth = 0;
_i = ds_list_size(g.dl_TILE_DEPTHS) - 1;
while (_i >= 0)
{
    _depth = ds_list_find_value(g.dl_TILE_DEPTHS, _i);
    _idx = abs(_depth);
    if (_idx >= _GROUP2_BASE)
    {
        _idx -= _GROUP2_BASE;
    }
    else
    {
        _idx -= _GROUP1_BASE;
    }
    _idx = _idx div 16;
    _idx = global.PI_BGR1 + _idx;
    ds_map_set(dm_depth_pi, hex_str(abs(_depth)), _idx);
    _i--;
}
TRIFORCE_PI = global.PI_MOB_BLU;
triforce_pi = TRIFORCE_PI;
global.spell_unaffordable_pi = 0;
global.spell_futile_pi = 0;
_datakey1 = "_Palette_Index";
PAL_POS_GUI1 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_GUI1) + _dk_Palette_Position), get_pal_pos(global.PI_GUI1));
PAL_POS_GUI2 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_GUI2) + _dk_Palette_Position), get_pal_pos(global.PI_GUI2));
PAL_POS_GUI3 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_GUI3) + _dk_Palette_Position), get_pal_pos(global.PI_GUI3));
PAL_POS_GUI4 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_GUI4) + _dk_Palette_Position), get_pal_pos(global.PI_GUI4));
PAL_POS_PC_1 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_PC1) + _dk_Palette_Position), get_pal_pos(global.PI_PC1));
PAL_POS_PC_2 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_DISGUISE_PC) + _dk_Palette_Position), get_pal_pos(global.PI_DISGUISE_PC));
PAL_POS_PC_3 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_SPELL_PC1) + _dk_Palette_Position), get_pal_pos(global.PI_SPELL_PC1));
PAL_POS_CUC1 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_CUCCO1) + _dk_Palette_Position), get_pal_pos(global.PI_CUCCO1));
PAL_POS_CUC2 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_DISGUISE_CUCCO) + _dk_Palette_Position), get_pal_pos(global.PI_DISGUISE_CUCCO));
PAL_POS_BGR1 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_BGR1) + _dk_Palette_Position), get_pal_pos(global.PI_BGR1));
PAL_POS_BGR2 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_BGR2) + _dk_Palette_Position), get_pal_pos(global.PI_BGR2));
PAL_POS_BGR3 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_BGR3) + _dk_Palette_Position), get_pal_pos(global.PI_BGR3));
PAL_POS_BGR4 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_BGR4) + _dk_Palette_Position), get_pal_pos(global.PI_BGR4));
PAL_POS_MOB1 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_MOB_ORG) + _dk_Palette_Position), get_pal_pos(global.PI_MOB_ORG));
PAL_POS_MOB2 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_MOB_RED) + _dk_Palette_Position), get_pal_pos(global.PI_MOB_RED));
PAL_POS_MOB3 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_MOB_BLU) + _dk_Palette_Position), get_pal_pos(global.PI_MOB_BLU));
PAL_POS_MOB4 = val(ds_map_find_value(dm_pal_data, hex_str(global.PI_MOB_PUR) + _dk_Palette_Position), get_pal_pos(global.PI_MOB_PUR));
PAL_POS_GUI1_DARK = PAL_POS_GUI1 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_GUI2_DARK = PAL_POS_GUI2 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_GUI3_DARK = PAL_POS_GUI3 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_PC_1_DARK = PAL_POS_PC_1 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_PC_2_DARK = PAL_POS_PC_2 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_PC_3_DARK = PAL_POS_PC_3 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_CUC1_DARK = PAL_POS_CUC1 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_CUC2_DARK = PAL_POS_CUC2 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_BGR1_DARK = PAL_POS_BGR1 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_BGR2_DARK = PAL_POS_BGR2 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_BGR3_DARK = PAL_POS_BGR3 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_BGR4_DARK = PAL_POS_BGR4 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_MOB1_DARK = PAL_POS_MOB1 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_MOB2_DARK = PAL_POS_MOB2 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_MOB3_DARK = PAL_POS_MOB3 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_POS_MOB4_DARK = PAL_POS_MOB4 + (COL_PER_SET * global.PAL_CHAR_PER_COLOR);
PAL_BASE = build_pal(ds_list_find_value(dl_BASE_COLORS, 0), ds_list_find_value(dl_BASE_COLORS, 1), ds_list_find_value(dl_BASE_COLORS, 2), ds_list_find_value(dl_BASE_COLORS, 3), ds_list_find_value(dl_BASE_COLORS, 4), ds_list_find_value(dl_BASE_COLORS, 5), ds_list_find_value(dl_BASE_COLORS, 6), ds_list_find_value(dl_BASE_COLORS, 7));
PAL_GUI1 = build_pal(C_WHT1, C_RED3, C_VLT3);
PAL_GUI2 = build_pal(C_GRY1, C_GRY4, C_BLK1);
PAL_GUI3 = build_pal(C_GRY1, C_RED4, C_VLT4);
PAL_GUI4 = build_pal(C_WHT1, C_RED3, C_VLT3);
PAL_MENU_BLU1 = build_pal(C_WHT1, C_BLU2, C_VLT3);
PAL_MENU_BLU2 = build_pal(C_WHT1, C_BLU2, C_BLU3);
PAL_PC_1 = build_pal(C_RED1, C_GRN2, C_YLW3, C_BLK1, C_SWDH, -2, -2, -2);
PAL_PC_2 = build_pal(C_RED1, C_RED3, C_YLW3, C_BLK1, C_SWDH, -2, -2, -2);
PAL_PC_3 = build_pal(C_RED1, C_BLU3, C_GRY4, C_BLK1, C_SWDH, -2, -2, -2);
PAL_PC_C = build_pal(C_RED1, C_RED3, C_BLK1, C_BLK1, C_SWDH, -2, -2, -2);
PAL_PC_4 = build_pal(C_BLU2, C_VLT4, C_VLT4, C_BLK1, -2, -2, -2, -2);
PAL_PC_5 = build_pal(C_WHT1, C_BLU1, C_BLU1, C_BLK1, -2, -2, -2, -2);
PAL_PC_6 = build_pal(C_VLT3, C_WHT1, C_WHT1, C_BLK1, -2, -2, -2, -2);
PAL_PC_7 = build_pal(C_BLU2, C_BLU3, C_VLT4, C_BLK1, -2, -2, -2, -2);
PAL_PC_A = build_pal(C_BLU2, C_VLT3, C_VLT4, C_BLK1, -2, -2, -2, -2);
PAL_PC_B = build_pal(C_BLU2, C_VLT2, C_VLT4, C_BLK1, -2, -2, -2, -2);
PAL_CUC1 = build_pal(C_WHT1, C_ORG2, C_GRN3, C_BLK1, -2, -2, -2, -2);
PAL_CUC2 = build_pal(C_WHT1, C_ORG2, C_RED3, C_BLK1, -2, -2, -2, -2);
PAL_CUC3 = build_pal(C_WHT1, C_ORG2, C_BLU3, C_BLK1, -2, -2, -2, -2);
PAL_CUC5 = build_pal(C_WHT1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_MOB_ORG1 = build_pal(C_WHT1, C_ORG2, C_RED3, C_BLK1, -2, -2, -2, -2);
PAL_MOB_RED1 = build_pal(C_WHT1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_MOB_RED2 = build_pal(C_WHT1, C_RED3, C_ORG4, C_BLK1, -2, -2, -2, -2);
PAL_MOB_BLU1 = build_pal(C_WHT1, C_CYN2, C_CYN4, C_BLK1, -2, -2, -2, -2);
PAL_MOB_BLU2 = build_pal(C_WHT1, C_BLU2, C_BLU4, C_BLK1, -2, -2, -2, -2);
PAL_MOB_BLU3 = build_pal(C_WHT1, C_CYN2, C_BLU3, C_BLK1, -2, -2, -2, -2);
PAL_MOB_PUR1 = build_pal(C_WHT1, C_PUR3, C_PUR4, C_BLK1, -2, -2, -2, -2);
PAL_MOB_PUR2 = strReplaceAt(PAL_MOB_PUR1, get_pal_col_pos(0, "B"), global.PAL_CHAR_PER_COLOR, color_str(C_BLK1));
PAL_MOB_PUR2 = strReplaceAt(PAL_MOB_PUR2, get_pal_col_pos(0, "K"), global.PAL_CHAR_PER_COLOR, color_str(get_pal_color(PAL_MOB_PUR2, 0, "B")));
PAL_NPC_ORG1 = PAL_MOB_ORG1;
PAL_NPC_RED1 = build_pal(C_RED1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_NPC_BLU1 = build_pal(C_RED1, C_VLT3, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_NPC_BLU2 = PAL_MOB_BLU1;
PAL_NPC_PUR1 = build_pal(C_RED1, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_NPC_PUR2 = strReplaceAt(PAL_NPC_PUR1, get_pal_col_pos(0, "B"), global.PAL_CHAR_PER_COLOR, color_str(C_PUR4));
PAL_NPC_PUR2 = strReplaceAt(PAL_NPC_PUR2, get_pal_col_pos(0, "K"), global.PAL_CHAR_PER_COLOR, color_str(get_pal_color(PAL_NPC_PUR2, 0, "B")));
PAL_NPC_PUR3 = strReplaceAt(PAL_NPC_PUR1, get_pal_col_pos(0, "B"), global.PAL_CHAR_PER_COLOR, color_str(C_YLW4));
PAL_NPC_PUR3 = strReplaceAt(PAL_NPC_PUR3, get_pal_col_pos(0, "K"), global.PAL_CHAR_PER_COLOR, color_str(get_pal_color(PAL_NPC_PUR3, 0, "B")));
PAL_NPC_PUR4 = build_pal(C_RED1, C_GRY2, C_PUR4, C_BLK1, -2, -2, -2, -2);
PAL_NPC_SET1 = PAL_NPC_ORG1 + PAL_NPC_RED1 + PAL_NPC_BLU1 + PAL_NPC_PUR1;
PAL_NPC_SET2 = PAL_NPC_ORG1 + PAL_NPC_RED1 + PAL_NPC_BLU2 + PAL_NPC_PUR1;
PAL_NPC_SET3 = PAL_NPC_ORG1 + PAL_NPC_RED1 + PAL_NPC_BLU2 + PAL_NPC_PUR3;
PAL_MOB_SET1 = PAL_MOB_ORG1 + PAL_MOB_RED1 + PAL_MOB_BLU1 + PAL_MOB_PUR2;
PAL_MOB_SET2 = PAL_MOB_ORG1 + PAL_MOB_RED2 + PAL_MOB_BLU2 + PAL_MOB_PUR2;
PAL_MOB_SET3 = PAL_MOB_ORG1 + PAL_MOB_RED2 + PAL_MOB_BLU1 + PAL_MOB_PUR2;
PAL_MOB_SET4 = PAL_MOB_ORG1 + PAL_MOB_RED1 + PAL_MOB_BLU1 + PAL_MOB_PUR2;
PAL_MOB_SET5 = PAL_MOB_ORG1 + PAL_MOB_RED2 + PAL_MOB_BLU3 + PAL_MOB_PUR2;
var _BGR00 = build_pal(C_BLK1, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR01 = build_pal(C_VLT3, C_VLT4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR02 = build_pal(C_VLT4, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR03 = build_pal(C_BLK1, C_BLK1, C_GRY4, C_BLK1, -2, -2, -2, -2);
var _BGR04 = build_pal(C_CYN4, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR05 = build_pal(C_BLK1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR06 = build_pal(C_VLT3, C_BLU4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR07 = build_pal(C_CYN4, C_BLU4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR08 = build_pal(C_BLU4, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR09 = build_pal(C_ORG2, C_ORG4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _BGR0A = build_pal(C_GRY4, C_BLK1, C_GRY3, C_BLK1, -2, -2, -2, -2);
var _BGR0B = build_pal(C_VLT4, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _MOB00 = build_pal(C_BLK1, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _MOB01 = build_pal(C_ORG2, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _MOB02 = build_pal(C_RED3, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _MOB03 = build_pal(C_BLU2, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _MOB04 = build_pal(C_PUR3, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
PAL_SET_GUI = "";
if (val(ds_map_find_value(global.dm_pi, "GUI_Count")) > 0)
{
    PAL_SET_GUI += PAL_GUI1;
}
if (val(ds_map_find_value(global.dm_pi, "GUI_Count")) > 1)
{
    PAL_SET_GUI += PAL_GUI2;
}
if (val(ds_map_find_value(global.dm_pi, "GUI_Count")) > 2)
{
    PAL_SET_GUI += PAL_GUI3;
}
if (val(ds_map_find_value(global.dm_pi, "GUI_Count")) > 3)
{
    PAL_SET_GUI += PAL_GUI4;
}
PAL_SET_PC_0 = "";
for (_i = global.PI_SPELL_PC1; _i < (global.PI_SPELL_PC1 + val(ds_map_find_value(global.dm_pi, "SPELL_PC_Count"))); _i++)
{
    switch (_i)
    {
        case global.PI_SPELL_PC1:
            PAL_SET_PC_0 += PAL_PC_4;
            break;
        case global.PI_SPELL_PC2:
            PAL_SET_PC_0 += PAL_PC_5;
            break;
        case global.PI_SPELL_PC3:
            PAL_SET_PC_0 += PAL_PC_6;
            break;
    }
}
_a = min(global.PI_PC1, global.PI_DISGUISE_PC);
var _b = max(global.PI_PC3, global.PI_DISGUISE_PC);
PAL_SET_PC_1 = "";
PAL_SET_PC_2 = "";
for (_i = _a; _i <= _b; _i++)
{
    switch (_i)
    {
        case global.PI_PC1:
            PAL_SET_PC_1 += PAL_PC_1;
            PAL_SET_PC_2 += PAL_PC_7;
            break;
        case global.PI_PC2:
            PAL_SET_PC_1 += PAL_PC_2;
            PAL_SET_PC_2 += PAL_PC_A;
            break;
        case global.PI_PC3:
            PAL_SET_PC_1 += PAL_PC_3;
            PAL_SET_PC_2 += PAL_PC_B;
            break;
        case global.PI_DISGUISE_PC:
            PAL_SET_PC_1 += PAL_PC_C;
            PAL_SET_PC_2 += PAL_PC_A;
            break;
    }
}
_a = min(global.PI_CUCCO1, global.PI_DISGUISE_CUCCO);
_b = max(global.PI_CUCCO3, global.PI_DISGUISE_CUCCO);
PAL_SET_CUC1 = "";
for (_i = _a; _i <= _b; _i++)
{
    switch (_i)
    {
        case global.PI_CUCCO1:
            PAL_SET_CUC1 += PAL_CUC1;
            break;
        case global.PI_CUCCO2:
            PAL_SET_CUC1 += PAL_CUC2;
            break;
        case global.PI_CUCCO3:
            PAL_SET_CUC1 += PAL_CUC3;
            break;
        case global.PI_DISGUISE_CUCCO:
            PAL_SET_CUC1 += PAL_CUC5;
            break;
    }
}
PAL_SET_CUC2 = PAL_SET_PC_2;
PAL_SET2 = PAL_BASE + PAL_SET_GUI + PAL_SET_PC_1 + PAL_SET_PC_0 + PAL_SET_CUC1;
PAL_SET3 = PAL_BASE + PAL_SET_GUI + PAL_SET_PC_2 + PAL_SET_PC_0 + PAL_SET_CUC2;
var _PAL_GRP2 = _MOB00 + _MOB00 + _MOB00 + _MOB00;
var _PAL_GRP3 = _MOB01 + _MOB02 + _MOB03 + _MOB04;
var _RM_PAL_00 = PAL_SET3 + _BGR01 + _BGR01 + _BGR0B + _BGR02 + _PAL_GRP2;
var _RM_PAL_01 = PAL_SET3 + _BGR09 + _BGR09 + _BGR0B + _BGR02 + _PAL_GRP3;
var _RM_PAL_10 = PAL_SET3 + _BGR04 + _BGR02 + _BGR0B + _BGR02 + _PAL_GRP2;
var _RM_PAL_11 = PAL_SET3 + _BGR07 + _BGR08 + _BGR0B + _BGR02 + _PAL_GRP3;
var _RM_PAL_12 = PAL_SET3 + _BGR04 + _BGR02 + _BGR00 + _BGR02 + _PAL_GRP2;
var _RM_PAL_13 = PAL_SET3 + _BGR07 + _BGR08 + _BGR0A + _BGR02 + _PAL_GRP3;
pal_rm_dark_idx = 0;
_a = 0;
var _CAV1 = _a++;
var _DGN1 = _a++;
var _DGN2 = _a++;
dg_pal_rm_dark = ds_grid_create(_a, g.RM_BRIGHTNESS_MAX);
_i = ds_grid_height(dg_pal_rm_dark) - 1;
while (_i >= 0)
{
    ds_grid_set(dg_pal_rm_dark, _CAV1, _i, _RM_PAL_01);
    ds_grid_set(dg_pal_rm_dark, _DGN1, _i, _RM_PAL_11);
    ds_grid_set(dg_pal_rm_dark, _DGN2, _i, _RM_PAL_13);
    _i--;
}
ds_grid_set(dg_pal_rm_dark, _CAV1, 0, _RM_PAL_00);
ds_grid_set(dg_pal_rm_dark, _DGN1, 0, _RM_PAL_10);
ds_grid_set(dg_pal_rm_dark, _DGN2, 0, _RM_PAL_12);
var _SET1 = build_pal(C_RED3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _PAL1 = build_pal(C_WHT1, C_WHT1, C_WHT1, C_BLK1, -2, -2, -2, -2);
var _PAL2 = build_pal(C_RED1, C_GRY1, C_PUR4, C_BLK1, -2, -2, -2, -2);
var _PAL3 = PAL_MOB_ORG1;
var _PAL4 = build_pal(C_WHT2, C_WHT1, C_ORG4, C_BLK1, -2, -2, -2, -2);
var _PAL5 = build_pal(C_ORG2, C_ORG2, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _PAL6 = build_pal(C_RED2, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _PAL7 = build_pal(C_WHT1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _PAL8 = build_pal(C_WHT1, C_CYN2, C_BLK1, C_BLK1, -2, -2, -2, -2);
var _dk = room_get_name(rmB_FileSelect);
ds_map_set(dm_pal_data, _dk, PAL_SET2);
ds_map_set(dm_pal_data, _dk, ds_map_find_value(dm_pal_data, _dk) + (_PAL4 + _PAL1 + _PAL1 + _PAL2));
ds_map_set(dm_pal_data, _dk, ds_map_find_value(dm_pal_data, _dk) + (PAL_MOB_ORG1 + PAL_MOB_RED2 + _PAL5 + _PAL2));
_dk = room_get_name(rmB_ContinueSave);
ds_map_set(dm_pal_data, _dk, PAL_SET2);
ds_map_set(dm_pal_data, _dk, ds_map_find_value(dm_pal_data, _dk) + (_PAL6 + _PAL1 + _PAL1 + _PAL2));
ds_map_set(dm_pal_data, _dk, ds_map_find_value(dm_pal_data, _dk) + (_PAL3 + _PAL7 + _PAL8 + _PAL2));
ds_map_set(dm_pal_data, room_get_name(rmB_Start), val(ds_map_find_value(dm_pal_data, room_get_name(rmB_FileSelect))));
ds_map_set(dm_pal_data, room_get_name(rmB_Start_Wide), val(ds_map_find_value(dm_pal_data, room_get_name(rmB_Start))));
OW_PAL = PAL_SET2;
OW_PAL += build_pal(C_CYN1, C_BLU3, C_BLK1, C_BLK1, -2, -2, -2, -2);
OW_PAL += build_pal(C_WHT1, C_YGR2, C_YGR3, C_BLK1, -2, -2, -2, -2);
OW_PAL += build_pal(C_WHT1, C_YLW2, C_ORG3, C_BLK1, -2, -2, -2, -2);
OW_PAL += build_pal(C_WHT1, C_YLW2, C_GRY3, C_BLK1, -2, -2, -2, -2);
OW_PAL += PAL_MOB_ORG1;
OW_PAL += PAL_MOB_RED2;
OW_PAL += PAL_MOB_BLU2;
OW_PAL += PAL_MOB_PUR1;
pal_rm_file = undefined;
pal_rm_def = undefined;
pal_rm_curr = "";
pal_rm_new = "";
pal_rm_dark = undefined;
pal_rm_dark_DEFAULT = ds_grid_get(dg_pal_rm_dark, 0, 0);
pal_rm_DEFAULT = "";
for (_i = 0; _i < PAL_PER_SET; _i++)
{
    switch (_i)
    {
        default:
            pal_rm_DEFAULT += PAL_BASE;
            break;
        case global.PI_BASE:
            pal_rm_DEFAULT += PAL_BASE;
            break;
        case global.PI_GUI1:
            pal_rm_DEFAULT += PAL_GUI1;
            break;
        case global.PI_GUI2:
            pal_rm_DEFAULT += PAL_GUI2;
            break;
        case global.PI_GUI3:
            pal_rm_DEFAULT += PAL_GUI3;
            break;
        case global.PI_GUI4:
            pal_rm_DEFAULT += PAL_GUI4;
            break;
        case global.PI_PC1:
            pal_rm_DEFAULT += PAL_PC_1;
            break;
        case global.PI_PC2:
            pal_rm_DEFAULT += PAL_PC_2;
            break;
        case global.PI_PC3:
            pal_rm_DEFAULT += PAL_PC_3;
            break;
        case global.PI_DISGUISE_PC:
            pal_rm_DEFAULT += PAL_PC_C;
            break;
        case global.PI_SPELL_PC1:
            pal_rm_DEFAULT += PAL_PC_4;
            break;
        case global.PI_SPELL_PC2:
            pal_rm_DEFAULT += PAL_PC_5;
            break;
        case global.PI_SPELL_PC3:
            pal_rm_DEFAULT += PAL_PC_6;
            break;
        case global.PI_CUCCO1:
            pal_rm_DEFAULT += PAL_CUC1;
            break;
        case global.PI_CUCCO2:
            pal_rm_DEFAULT += PAL_CUC2;
            break;
        case global.PI_CUCCO3:
            pal_rm_DEFAULT += PAL_CUC3;
            break;
        case global.PI_DISGUISE_CUCCO:
            pal_rm_DEFAULT += PAL_CUC5;
            break;
        case global.PI_BGR1:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_BGR2:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_BGR3:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_BGR4:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_BGR5:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_MOB_ORG:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_MOB_RED:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_MOB_BLU:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_MOB_PUR:
            pal_rm_DEFAULT += _SET1;
            break;
        case global.PI_MOB_A:
            pal_rm_DEFAULT += _SET1;
            break;
    }
}
pal_rm_DEFAULT += pal_rm_dark_DEFAULT;
dg_pal_seq = ds_grid_create(0, 4);
var _idx = ds_grid_width(dg_pal_seq) - 1;
ds_grid_resize(dg_pal_seq, ++_idx + 1, ds_grid_height(dg_pal_seq));
ds_grid_set(dg_pal_seq, _idx, 0, build_pal(C_WHT1, C_ORG3, C_WHT1, C_BLK1, -2, -2, -2, -2));
ds_grid_set(dg_pal_seq, _idx, 1, build_pal(C_WHT1, C_ORG2, C_WHT1, C_BLK1, -2, -2, -2, -2));
ds_grid_set(dg_pal_seq, _idx, 2, build_pal(C_WHT1, C_ORG1, C_WHT1, C_BLK1, -2, -2, -2, -2));
ds_grid_set(dg_pal_seq, _idx, 3, build_pal(C_WHT1, C_ORG1, C_WHT1, C_BLK1, -2, -2, -2, -2));
pal_seq_idx2 = 0;
_datakey1 = "_Palette_Index";
dg_PI_SEQ = ds_grid_create(16, 4);
ds_grid_clear(dg_PI_SEQ, PI_ERR0);
ds_grid_set(dg_PI_SEQ, 0, 0, global.PI_PC1);
ds_grid_set(dg_PI_SEQ, 0, 1, global.PI_MOB_ORG);
ds_grid_set(dg_PI_SEQ, 0, 2, global.PI_MOB_RED);
ds_grid_set(dg_PI_SEQ, 0, 3, global.PI_MOB_BLU);
ds_grid_set(dg_PI_SEQ, 1, 0, global.PI_CUCCO1);
ds_grid_set(dg_PI_SEQ, 1, 1, ds_grid_get(dg_PI_SEQ, 0, 1));
ds_grid_set(dg_PI_SEQ, 1, 2, ds_grid_get(dg_PI_SEQ, 0, 2));
ds_grid_set(dg_PI_SEQ, 1, 3, ds_grid_get(dg_PI_SEQ, 0, 3));
ds_grid_set(dg_PI_SEQ, 4, 0, global.PI_SPELL_PC3);
ds_grid_set(dg_PI_SEQ, 4, 1, global.PI_SPELL_PC1);
ds_grid_set(dg_PI_SEQ, 4, 2, global.PI_SPELL_PC2);
ds_grid_set(dg_PI_SEQ, 4, 3, global.PI_SPELL_PC1);
ds_grid_set(dg_PI_SEQ, 5, 0, ds_grid_get(dg_PI_SEQ, 4, 0));
ds_grid_set(dg_PI_SEQ, 5, 1, ds_grid_get(dg_PI_SEQ, 4, 1));
ds_grid_set(dg_PI_SEQ, 5, 2, ds_grid_get(dg_PI_SEQ, 4, 2));
ds_grid_set(dg_PI_SEQ, 5, 3, ds_grid_get(dg_PI_SEQ, 4, 3));
ds_grid_set(dg_PI_SEQ, 8, 0, global.PI_GUI1 + PI_DRK1);
ds_grid_set(dg_PI_SEQ, 8, 1, global.PI_MOB_PUR + PI_DRK1);
ds_grid_set(dg_PI_SEQ, 8, 2, ds_grid_get(dg_PI_SEQ, 8, 0));
ds_grid_set(dg_PI_SEQ, 8, 3, ds_grid_get(dg_PI_SEQ, 8, 1));
var _FALL_SPEED_DEFAULT = 2;
var _STRIPE_W = 8;
var _current_type_ = "1";
global.FallScene_IS_SURFACE = 1;
global.FallScene_BACKGROUND_COLOR = C_BLK1;
global.FallScene_dm = ds_map_create();
ds_map_set(global.FallScene_dm, "_Stripe_Width", _STRIPE_W);
ds_map_set(global.FallScene_dm, "_Current_Type", string(_current_type_));
ds_map_set(global.FallScene_dm, "_Current_Fall_Direction", 4);
ds_map_set(global.FallScene_dm, "_Counter", 1);
ds_map_set(global.FallScene_dm, "_Fall_Speed_Default", _FALL_SPEED_DEFAULT);
var _type = 1;
var _type_ = string(_type);
var _num = 0;
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_CYN3);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_CYN4);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_CYN2);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + "_Count", _num);
ds_map_set(global.FallScene_dm, _type_ + "_Image", -1);
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Width", viewW());
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Height", (viewH() div _STRIPE_W) * _STRIPE_W);
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Height", ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Height") + (sign(viewH() % _STRIPE_W) * _STRIPE_W));
ds_map_set(global.FallScene_dm, _type_ + "_Fall" + "_Speed", ds_map_find_value(global.FallScene_dm, "_Fall_Speed_Default"));
_num = 0;
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", "RBWGMKYC");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_BGR1);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 1a");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", "BWRGKYMC");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_BGR1);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 1b");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", global.PAL_BASE_COLOR_ORDER);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_BGR1);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 1c");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + "_Count", _num);
_type++;
_type_ = string(_type);
_num = 0;
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_RED3);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_RED4);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + hex_str(++_num), C_RED2);
ds_map_set(global.FallScene_dm, _type_ + "_Color" + "_Count", _num);
ds_map_set(global.FallScene_dm, _type_ + "_Image", -1);
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Width", (viewW() div _STRIPE_W) * _STRIPE_W);
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Width", ds_map_find_value(global.FallScene_dm, _type_ + "_Image" + "_Width") + (sign(viewW() % _STRIPE_W) * _STRIPE_W));
ds_map_set(global.FallScene_dm, _type_ + "_Image" + "_Height", viewH());
ds_map_set(global.FallScene_dm, _type_ + "_Fall" + "_Speed", round(val(ds_map_find_value(global.FallScene_dm, _current_type_ + "_Fall" + "_Speed"), _FALL_SPEED_DEFAULT) + (val(ds_map_find_value(global.FallScene_dm, _current_type_ + "_Fall" + "_Speed"), _FALL_SPEED_DEFAULT) * (viewH() / viewW()))));
_num = 0;
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", "RBWGMKYC");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_MOB_PUR);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 2a");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", "BWRGKYMC");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_MOB_PUR);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 2b");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(++_num) + "_Color" + "_Order", global.PAL_BASE_COLOR_ORDER);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Parent", global.PI_MOB_PUR);
ds_map_set(global.FallScene_dm, _type_ + "_PI" + hex_str(_num) + "_Name", "fall scene 2c");
ds_map_set(global.FallScene_dm, _type_ + "_PI" + "_Count", _num);
ds_map_set(global.FallScene_dm, "_Type_Count", _type);
ds_map_set(global.FallScene_dm, "_Current_Image", ds_map_find_value(global.FallScene_dm, _current_type_ + "_Image"));
ds_map_set(global.FallScene_dm, "_Current_Image_Width", 0);
ds_map_set(global.FallScene_dm, "_Current_Image_Height", 0);
ds_map_set(global.FallScene_dm, "_Current_Fall_Speed", ds_map_find_value(global.FallScene_dm, _current_type_ + "_Fall" + "_Speed"));
ds_map_set(global.FallScene_dm, "_Base_PI", global.PI_BGR1);
ds_map_set(global.FallScene_dm, "_Current_PI", 0);
ds_map_set(global.FallScene_dm, "_PI_Sequence_Index", 0);
ds_map_set(global.FallScene_dm, "_PC_can_draw", 0);
ds_map_set(global.FallScene_dm, "_PC_PI", global.PI_PC1);
ds_map_set(global.FallScene_dm, "_Base_Y", 32);
ds_map_set(global.FallScene_dm, "_Current_y", 0);
ds_map_set(global.FallScene_dm, "_Base_X", (viewW_() - viewH_()) + ds_map_find_value(global.FallScene_dm, "_Base_Y"));
ds_map_set(global.FallScene_dm, "_Base_X", ds_map_find_value(global.FallScene_dm, "_Base_X") - 48);
ds_map_set(global.FallScene_dm, "_Current_x", 0);
ds_map_set(global.FallScene_dm, "_Current_ScaleX", 1);
ds_list_copy(_dl, dl_BASE_COLORS);
_i = val(ds_map_find_value(global.FallScene_dm, "_Type_Count")) - 1;
while (_i >= 0)
{
    _type_ = string(_i + 1);
    for (var _j = 0; _j < global.COLORS_PER_PALETTE; _j++)
    {
        ds_list_set(_dl, _j, val(ds_map_find_value(global.FallScene_dm, _type_ + "_Color" + hex_str(_j + 1)), ds_list_find_value(dl_BASE_COLORS, _j)));
    }
    ds_map_set(global.FallScene_dm, _type_ + "_Palette", build_pal(ds_list_find_value(_dl, 0), ds_list_find_value(_dl, 1), ds_list_find_value(_dl, 2), ds_list_find_value(_dl, 3), ds_list_find_value(_dl, 4), ds_list_find_value(_dl, 5), ds_list_find_value(_dl, 6), ds_list_find_value(_dl, 7)));
    _i--;
}
p_init_palette_data();
instance_create(0, 0, PaletteEditor);
shader_set(shd_pal_swapper);
shader_set_uniform_f(shader_get_uniform(shd_pal_swapper, "ALPHA0_COLOR"), ((global.C_ALPHA0 >> 16) & 255) / 255, ((global.C_ALPHA0 >> 8) & 255) / 255, ((global.C_ALPHA0 >> 0) & 255) / 255);
shader_reset();
ds_list_destroy(_dl);
_dl = undefined;
