var _START_TIME = current_time;
show_debug_message("");
show_debug_message("LevelUpMenu_Create() START");
var _MIN = min(0, 1, 2);
var _MAX = max(0, 1, 2);
var _TEXT_LVL_ATK = "ATTACK";
var _TEXT_LVL_MAG = "MAGIC";
var _TEXT_LVL_LIF = "LIFE";
var _TEXT_NEXT = "NEXT";
var _TEXT_CANCEL = "CANCEL";
var _TEXT_WILL = "WILL";
var _TEXT_GO_UP = "GO UP";
g.LEVEL_MENU = id;
var _idx = 0;
IDX_TEXT_CLM = _idx++;
IDX_TEXT_ROW = _idx++;
IDX_TEXT = _idx++;
IDX_LVLS_ROW = _idx++;
IDX_ICON_SPR = _idx++;
IDX_CAN_LVL = _idx++;
var _count = _MAX + 1;
_count += 5;
dg_DATA = ds_grid_create(_count, _idx + 1);
LVL_SECTIONS_ROW = 4;
LVL_SECTION_ROWS = 5;
CLMS = g.GUI_WIN_CLMS1;
ROWS = 2;
ROWS += 3;
ROWS += (LVL_SECTION_ROWS * 3);
CLM_LVL_TEXT = CLMS - 1 - max(string_length(_TEXT_LVL_ATK), string_length(_TEXT_LVL_MAG), string_length(_TEXT_LVL_LIF));
CLM_LVL_ICON = CLMS - 1 - 9;
CLM_XP = 1;
var _dm_text = ds_map_create();
ds_map_set(_dm_text, hex_str(0), _TEXT_LVL_ATK);
ds_map_set(_dm_text, hex_str(1), _TEXT_LVL_MAG);
ds_map_set(_dm_text, hex_str(2), _TEXT_LVL_LIF);
for (var _i = _MIN; _i <= _MAX; _i++)
{
    ds_grid_set(dg_DATA, _i, IDX_TEXT, ds_map_find_value(_dm_text, hex_str(_i)));
    ds_grid_set(dg_DATA, _i, IDX_LVLS_ROW, LVL_SECTIONS_ROW + (LVL_SECTION_ROWS * (_i - _MIN)));
    ds_grid_set(dg_DATA, _i, IDX_TEXT_CLM, CLM_LVL_TEXT);
    ds_grid_set(dg_DATA, _i, IDX_TEXT_ROW, ds_grid_get(dg_DATA, _i, IDX_LVLS_ROW) + 1);
}
ds_map_destroy(_dm_text);
_dm_text = undefined;
ds_grid_set(dg_DATA, 0, IDX_ICON_SPR, global.SPR_ICON_ATK);
ds_grid_set(dg_DATA, 1, IDX_ICON_SPR, global.SPR_ICON_MAG);
ds_grid_set(dg_DATA, 2, IDX_ICON_SPR, global.SPR_ICON_LIF);
var _ROW_TEXT_NEXT = 1;
_idx = _MAX + 1;
ds_grid_set(dg_DATA, _idx, IDX_TEXT, _TEXT_CANCEL);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_CLM, CLMS - 1 - string_length(ds_grid_get(dg_DATA, _idx, IDX_TEXT)));
ds_grid_set(dg_DATA, _idx, IDX_TEXT_ROW, _ROW_TEXT_NEXT + 1);
_idx++;
ds_grid_set(dg_DATA, _idx, IDX_TEXT, _TEXT_NEXT);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_CLM, 1);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_ROW, _ROW_TEXT_NEXT);
_idx++;
ds_grid_set(dg_DATA, _idx, IDX_TEXT, "UP");
ds_grid_set(dg_DATA, _idx, IDX_TEXT_CLM, ds_grid_get(dg_DATA, _idx - 1, IDX_TEXT_CLM));
ds_grid_set(dg_DATA, _idx, IDX_TEXT_ROW, _ROW_TEXT_NEXT + 1);
_idx++;
WILL_GO_UP_IDX = _idx;
ds_grid_set(dg_DATA, _idx, IDX_TEXT, _TEXT_WILL);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_CLM, CLM_LVL_TEXT);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_ROW, ds_grid_get(dg_DATA, 0, IDX_TEXT_ROW) + 1);
_idx++;
ds_grid_set(dg_DATA, _idx, IDX_TEXT, _TEXT_GO_UP);
ds_grid_set(dg_DATA, _idx, IDX_TEXT_CLM, ds_grid_get(dg_DATA, _idx - 1, IDX_TEXT_CLM));
ds_grid_set(dg_DATA, _idx, IDX_TEXT_ROW, ds_grid_get(dg_DATA, _idx - 1, IDX_TEXT_ROW) + 1);
_idx++;
ARROW_SPR = 689;
PI_DEF = global.PI_GUI1;
ANIM_FRAMES_DEF = ROWS >> 1;
anim_frame = 0;
cnt_draw_rows = 0;
OPTION_CANCEL = 3;
var _E = "&";
var _H = "0";
var _V = "1";
var _C = "2";
var _POS = string_length(_TEXT_NEXT) + 2;
var _TSRC_DATA1 = _C + string_repeat(_H, CLMS - 2) + _C;
var _TSRC_DATA2 = _C + string_repeat(_H, CLMS - 2) + _C;
_TSRC_DATA2 = strReplaceAt(_TSRC_DATA2, _POS, 1, _C);
var _TSRC_DATA3 = _V + string_repeat(_E, CLMS - 2) + _V;
var _TSRC_DATA4 = _V + string_repeat(_E, CLMS - 2) + _V;
_TSRC_DATA4 = strReplaceAt(_TSRC_DATA4, _POS, 1, _V);
dl_tsrc_data = ds_list_create();
for (var _i = 0; _i < ROWS; _i++)
{
    ds_list_add(dl_tsrc_data, _TSRC_DATA3);
}
ds_list_set(dl_tsrc_data, 0, _TSRC_DATA2);
ds_list_set(dl_tsrc_data, LVL_SECTIONS_ROW - 1, _TSRC_DATA2);
for (var _i = 1; _i < (1 + (LVL_SECTIONS_ROW - 2)); _i++)
{
    ds_list_set(dl_tsrc_data, _i, _TSRC_DATA4);
}
for (var _i = 0; _i < 4; _i++)
{
    ds_list_set(dl_tsrc_data, LVL_SECTIONS_ROW + (LVL_SECTION_ROWS * _i), _TSRC_DATA1);
}
canDrawStatIcon = 1;
dl_xp_next_stat = ds_list_create();
ds_list_add(dl_xp_next_stat, 0, 0, 0);
srf_FRAME = 0;
show_debug_message("LevelUpMenu_Create() END. " + string(current_time - _START_TIME));
show_debug_message("");
