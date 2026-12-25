var _START_TIME = current_time;
show_debug_message("");
show_debug_message("PauseMenu_Create() START");
g.PAUSE_MENU = id;
mapDelay1 = 1;
mapDelay1_state_Backup = 0;
mapDelay1_state_dir_Backup = 0;
POSITIONING_VER = 3;
PI_MENU1 = global.PI_GUI1;
timer = 0;
timer0 = 0;
state_SPELL = 1;
state_ITEM = 2;
state_MAP = 3;
state = state_SPELL;
SCB_R = Input.A;
SCB_L = Input.B;
state_dir = 0;
DUR_ARROW_BLINK = 6;
rm_pal_on_open = p.pal_rm_DEFAULT;
PAL_MOBS = p.PAL_MOB_ORG1 + p.PAL_MOB_RED2;
Window_CLMS_DEF = g.GUI_WIN_CLMS1;
Window_ROWS_DEF = 23;
SpellWindow_CLMS = Window_CLMS_DEF;
SpellWindow_ROWS = Window_ROWS_DEF;
ItemWindow_CLMS = Window_CLMS_DEF;
ItemWindow_ROWS = Window_ROWS_DEF;
MapPaper_CLMS = 32;
MapPaper_ROWS = Window_ROWS_DEF - 2 - 2;
MapPaper_clms = MapPaper_CLMS;
MapPaper_rows = MapPaper_ROWS;
paper_drawn_clms = 0;
paper_drawn_rows = 0;
MapWindow_CLMS = MapPaper_CLMS + 2;
MapWindow_ROWS = Window_ROWS_DEF;
MapTerrain_CLMS = (MapPaper_CLMS - 2) << 1;
MapTerrain_ROWS = (MapPaper_ROWS - 2) << 1;
MapDungeon_CLMS = MapPaper_CLMS - 2;
MapDungeon_ROWS = MapPaper_ROWS - 2;
MapDungeon_PAD1 = 1;
ANIM_FRAMES_DEF = Window_ROWS_DEF >> 1;
ANIM_FRAMES_MAP = ANIM_FRAMES_DEF + ((MapWindow_CLMS - Window_CLMS_DEF) >> 1);
anim_frame = 0;
Window_W0 = Window_CLMS_DEF << 3;
Window_xl0 = 0;
Window_xl = 0;
Window_xr = 0;
Window_yt = 0;
Window_yb = 0;
Window_w = 0;
Window_h = 0;
Window_vertical_draw_section_count = 0;
Window_extra_draw_clms = 0;
Window_extra_draw_clms_w = 0;
Window_filler_clms = 0;
Window_draw_data_state = 0;
WindowBackground_can_draw = 0;
WindowBackground_COLOR1 = p.C_BLK1;
WindowBackground_color = global.BackgroundColor_scene;
WindowBackground_ALPHA1 = 1;
WindowBackground_alpha = 1;
WindowBackground_w = 0;
WindowBackground_h = 0;
WindowBackground_xl = 0;
WindowBackground_yt = 0;
MenuNav_can_draw = 0;
MenuNav_FONT = ds_list_find_value(global.dl_game_font, global.game_font_idx);
MenuNav_FONT_W = sprite_get_width(MenuNav_FONT);
MenuNav_FONT_H = sprite_get_height(MenuNav_FONT);
MenuNavL_sprite = 0;
MenuNavL_sprite_x = 0;
MenuNavL_sprite_y = 0;
MenuNavL_text_can_draw = 0;
MenuNavL_text = undefined;
MenuNavL_text_xl = 0;
MenuNavL_text_yt = 0;
MenuNavR_sprite = 0;
MenuNavR_sprite_x = 0;
MenuNavR_sprite_y = 0;
MenuNavR_text_can_draw = 0;
MenuNavR_text = undefined;
MenuNavR_text_xl = 0;
MenuNavR_text_yt = 0;
AreaName_can_draw = 0;
AreaName_FONT = ds_list_find_value(global.dl_game_font, global.game_font_idx);
AreaName_FONT_W = sprite_get_width(AreaName_FONT);
AreaName_FONT_H = sprite_get_height(AreaName_FONT);
AreaName_text = undefined;
AreaName_xl = 0;
AreaName_yt = 0;
COLOR_PAPER = p.C_YLW2;
Icons_can_draw = 0;
SPR_ICON_KEY = 673;
SPR_ICON_SPL = 670;
SPR_ICON_ITM = SPR_ICON_KEY;
SPR_ICON_MAP = 677;
SPR_ICON_PC1 = 672;
SPR_ICON_KSU = 675;
switch (POSITIONING_VER)
{
    case 1:
        Icons_Y = 124;
        Icons_PAD = 12;
        break;
    case 2:
        Icons_Y = 120;
        Icons_PAD = 14;
        break;
    case 3:
        Icons_Y = 120;
        Icons_PAD = 14;
        break;
}
Icons_x = 0;
Icons_y = 0;
dg_icons1 = ds_grid_create(0, 7);
var _i = -1;
ds_grid_resize(dg_icons1, ++_i + 1, ds_grid_height(dg_icons1));
ds_grid_set(dg_icons1, _i, 0, SPR_ICON_PC1);
ds_grid_set(dg_icons1, _i, 1, g.CHAR_TIMES + "X");
ds_grid_set(dg_icons1, _i, 2, 0);
ds_grid_set(dg_icons1, _i, 3, 0);
ds_grid_set(dg_icons1, _i, 4, PI_MENU1);
ds_grid_set(dg_icons1, _i, 5, 0);
ds_grid_set(dg_icons1, _i, 6, -1);
ds_grid_resize(dg_icons1, ++_i + 1, ds_grid_height(dg_icons1));
ds_grid_set(dg_icons1, _i, 0, SPR_ICON_KEY);
ds_grid_set(dg_icons1, _i, 1, g.CHAR_TIMES + "X");
ds_grid_set(dg_icons1, _i, 2, 0);
ds_grid_set(dg_icons1, _i, 3, 0);
ds_grid_set(dg_icons1, _i, 4, PI_MENU1);
ds_grid_set(dg_icons1, _i, 5, 0);
ds_grid_set(dg_icons1, _i, 6, 1);
ds_grid_resize(dg_icons1, ++_i + 1, ds_grid_height(dg_icons1));
ds_grid_set(dg_icons1, _i, 0, SPR_ICON_KSU);
ds_grid_set(dg_icons1, _i, 1, g.CHAR_TIMES + "X");
ds_grid_set(dg_icons1, _i, 2, 0);
ds_grid_set(dg_icons1, _i, 3, -1);
ds_grid_set(dg_icons1, _i, 4, global.PI_MOB_ORG);
ds_grid_set(dg_icons1, _i, 5, 0);
ds_grid_set(dg_icons1, _i, 6, 1);
Icons_COUNT = ds_grid_width(dg_icons1);
map_clm_off = 0;
map_row_off = 0;
dungeon_clms = 0;
dungeon_rows = 0;
dungeon_clms_visited = 0;
dungeon_rows_visited = 0;
dungeon_vis_rgt = 0;
dungeon_vis_lft = 0;
dungeon_vis_btm = 0;
dungeon_vis_top = 0;
dngn_map_pc_rc = 0;
DNGN_MAP_PC_SPR_WW_ = sprite_get_width(SPR_ICON_PC1) >> 1;
DNGN_MAP_PC_SPR_HH_ = sprite_get_height(SPR_ICON_PC1) >> 1;
dl_DngnEntranceArrow_SPR = ds_list_create();
ds_list_add(dl_DngnEntranceArrow_SPR, 0);
ds_list_add(dl_DngnEntranceArrow_SPR, 702);
ds_list_add(dl_DngnEntranceArrow_SPR, 703);
ds_list_add(dl_DngnEntranceArrow_SPR, 704);
ds_list_add(dl_DngnEntranceArrow_SPR, 705);
DngnEntranceArrow_XYOff = sprite_get_width(ds_list_find_value(dl_DngnEntranceArrow_SPR, 1)) >> 1;
DngnEntranceArrow_XYOff += 4;
MapAreaName = "???";
var _E = "&";
var _H = "0";
var _V = "1";
var _C = "2";
TSRC_HORZ = ds_list_find_value(g.dl_MenuFrame_TSRC, 0);
TSRC_VERT = ds_list_find_value(g.dl_MenuFrame_TSRC, 1);
TSRC_CORN = ds_list_find_value(g.dl_MenuFrame_TSRC, 2);
var _CLMS = Window_CLMS_DEF - 2;
sprDataStr1 = _C + string_repeat(_H, _CLMS) + _C;
sprDataStr2 = _V + string_repeat(_E, _CLMS) + _V;
sprDataStr3 = _V + string_repeat(_H, _CLMS) + _V;
sprDataStr4 = _C + _H + _H + string_repeat(_H, _CLMS) + _C;
sprDataStr5 = _V + _E + _E + string_repeat(_E, _CLMS) + _V;
sprDataStr6 = _V + _H + _C + string_repeat(_H, _CLMS) + _V;
sprDataStr7 = _V + _E + _V + string_repeat(_E, _CLMS) + _V;
sprDataStr8 = _C + _H + _C + string_repeat(_H, _CLMS) + _C;
var _WIN_MID_SECTION_COUNT = Window_ROWS_DEF;
_WIN_MID_SECTION_COUNT -= 4;
_WIN_MID_SECTION_COUNT = _WIN_MID_SECTION_COUNT >> 1;
dg_tdata_H = 3;
dg_win_tdata_spl = ds_grid_create(0, dg_tdata_H);
_idx = -1;
ds_grid_resize(dg_win_tdata_spl, ++_idx + 1, dg_tdata_H);
ds_grid_set(dg_win_tdata_spl, _idx, 0, sprDataStr1);
ds_grid_set(dg_win_tdata_spl, _idx, 1, sprDataStr2);
repeat (_WIN_MID_SECTION_COUNT)
{
    ds_grid_resize(dg_win_tdata_spl, ++_idx + 1, dg_tdata_H);
    ds_grid_set(dg_win_tdata_spl, _idx, 0, sprDataStr2);
    ds_grid_set(dg_win_tdata_spl, _idx, 1, sprDataStr2);
}
ds_grid_resize(dg_win_tdata_spl, ++_idx + 1, dg_tdata_H);
ds_grid_set(dg_win_tdata_spl, _idx, 0, sprDataStr3);
ds_grid_set(dg_win_tdata_spl, _idx, 1, sprDataStr2);
ds_grid_set(dg_win_tdata_spl, _idx, 2, sprDataStr1);
MenuFrame_srf_SPELL = 0;
MenuFrame_srf_SPELL_W = SpellWindow_CLMS << 3;
var _count = 0;
_i = ds_grid_width(dg_win_tdata_spl) - 1;
while (_i >= 0)
{
    for (_j = 0; _j < dg_tdata_H; _j++)
    {
        _count += (ds_grid_get(dg_win_tdata_spl, _i, _j) != 0);
    }
    _i--;
}
MenuFrame_srf_SPELL_H = _count << 3;
dg_win_tdata_itm = ds_grid_create(0, dg_tdata_H);
ds_grid_copy(dg_win_tdata_itm, dg_win_tdata_spl);
MenuFrame_srf_ITEM = 0;
MenuFrame_srf_ITEM_W = ItemWindow_CLMS << 3;
_count = 0;
_i = ds_grid_width(dg_win_tdata_itm) - 1;
while (_i >= 0)
{
    for (_j = 0; _j < dg_tdata_H; _j++)
    {
        _count += (ds_grid_get(dg_win_tdata_itm, _i, _j) != 0);
    }
    _i--;
}
MenuFrame_srf_ITEM_H = _count << 3;
dg_win_tdata_map = ds_grid_create(0, dg_tdata_H);
_idx = -1;
ds_grid_resize(dg_win_tdata_map, ++_idx + 1, dg_tdata_H);
ds_grid_set(dg_win_tdata_map, _idx, 0, sprDataStr4);
ds_grid_set(dg_win_tdata_map, _idx, 1, sprDataStr5);
repeat (_WIN_MID_SECTION_COUNT)
{
    ds_grid_resize(dg_win_tdata_map, ++_idx + 1, dg_tdata_H);
    ds_grid_set(dg_win_tdata_map, _idx, 0, sprDataStr5);
    ds_grid_set(dg_win_tdata_map, _idx, 1, sprDataStr5);
}
ds_grid_resize(dg_win_tdata_map, ++_idx + 1, dg_tdata_H);
ds_grid_set(dg_win_tdata_map, _idx, 0, sprDataStr6);
ds_grid_set(dg_win_tdata_map, _idx, 1, sprDataStr7);
ds_grid_set(dg_win_tdata_map, _idx, 2, sprDataStr8);
_count = (ANIM_FRAMES_MAP - ANIM_FRAMES_DEF) << 1;
_count -= 2;
_i = ds_grid_width(dg_win_tdata_map) - 1;
while (_i >= 0)
{
    for (_j = 0; _j < dg_tdata_H; _j++)
    {
        var _data = ds_grid_get(dg_win_tdata_map, _i, _j);
        if (_data != 0)
        {
            var _val = string_char_at(_data, 2);
            _val = string_repeat(_val, _count);
            _data = string_insert(_val, _data, 2);
            ds_grid_set(dg_win_tdata_map, _i, _j, _data);
        }
    }
    _i--;
}
MenuFrame_srf_MAP = 0;
MenuFrame_srf_MAP_W = MapWindow_CLMS << 3;
_count = 0;
_i = ds_grid_width(dg_win_tdata_map) - 1;
while (_i >= 0)
{
    for (_j = 0; _j < dg_tdata_H; _j++)
    {
        _count += (ds_grid_get(dg_win_tdata_map, _i, _j) != 0);
    }
    _i--;
}
MenuFrame_srf_MAP_H = _count << 3;
MenuFrameSeparator1_can_draw = 0;
MenuFrameSeparator1_W = 8;
MenuFrameSeparator1_SURF_XL = MenuFrame_srf_MAP_W - Window_W0;
MenuFrameMain_w = Window_W0;
MenuFrameMain_xl = 0;
MenuFrameMain_yt = 0;
MenuFrameMain_srf_xl = 0;
canDrawSpells = 0;
dl_spell_str = ds_list_create();
var _CHAR_MAX = 8;
for (_i = 0; _i < g.SPELL_COUNT; _i++)
{
    var _spell_name = string_letters(val(ds_map_find_value(g.dm_Spell, hex_str(1 << _i) + "_Name"), "_CUCCO"));
    if (!is_undefined(_spell_name))
    {
        _spell_name += string_repeat(".", _CHAR_MAX - string_length(_spell_name));
    }
    else
    {
        _spell_name = string_repeat(".", _CHAR_MAX);
    }
    ds_list_add(dl_spell_str, _spell_name);
}
Head_TEXT = "MAGIC";
Head_TEXT += string_repeat(".", _CHAR_MAX - string_length(Head_TEXT));
SPELL_TEXT_CUCCO = string_letters("_CUCCO");
SPELL_TEXT_CUCCO += string_repeat(".", _CHAR_MAX - string_length(SPELL_TEXT_CUCCO));
canDrawItems = 0;
var _PI_ITEM = global.PI_MOB_ORG;
var _SPR_ERROR = 712;
var _x1, _dist1, _y1, _dist2, _y2;
switch (POSITIONING_VER)
{
    case 1:
        ITEM_PAD2 = 4;
        _dist1 = 8 + ITEM_PAD2;
        _dist2 = 21;
        _x1 = 14;
        _y1 = 20;
        _y2 = 72;
        ITEMS_BAR1_Y = 55;
        ITEMS_BAR2_Y = 86;
        ITEMS_BAR3_Y = 112;
        break;
    case 2:
        _dist1 = 12;
        _dist2 = 21;
        _x1 = 14;
        _y1 = 18;
        _y2 = 71;
        ITEMS_BAR1_Y = 53;
        ITEMS_BAR2_Y = 86;
        ITEMS_BAR3_Y = 110;
        break;
    case 3:
        _dist1 = 12;
        _dist2 = 21;
        _x1 = 14;
        _y1 = 18;
        _y2 = 71;
        ITEMS_BAR1_Y = 53;
        ITEMS_BAR2_Y = 86;
        ITEMS_BAR3_Y = 110;
        break;
}
Items_Bar_COLOR1 = p.C_WHT0;
Items_Bar_COLOR2 = p.C_BLU0;
Items_Bar_W = (Window_CLMS_DEF - 2) << 3;
Items_Bar1_can_draw = 0;
Items_Bar1_XOFF = 8;
Items_Bar1_YOFF = ITEMS_BAR1_Y;
Items_Bar1_x = 0;
Items_Bar1_y = 0;
Items_Bar2_can_draw = 0;
Items_Bar2_XOFF = 8;
Items_Bar2_YOFF = ITEMS_BAR2_Y;
Items_Bar2_x = 0;
Items_Bar2_y = 0;
Items_Bar3_can_draw = 0;
Items_Bar3_XOFF = 8;
Items_Bar3_YOFF = ITEMS_BAR3_Y;
Items_Bar3_x = 0;
Items_Bar3_y = 0;
MainItems_can_draw = 0;
dg_items = ds_grid_create(0, 6);
var _GRID_HEIGHT = ds_grid_height(dg_items);
for (_i = 0; _i < 16; _i++)
{
    ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
    ds_grid_set(dg_items, _i, 0, 1 << _i);
    ds_grid_set(dg_items, _i, 1, _x1 + (_dist1 * (_i % 8)));
    ds_grid_set(dg_items, _i, 2, _y1 + (_dist2 * (_i div 8)));
    ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
    ds_grid_set(dg_items, _i, 4, _PI_ITEM);
    ds_grid_set(dg_items, _i, 5, 0);
}
_i--;
ITM_NOTE_IDX = ++_i;
ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
ds_grid_set(dg_items, _i, 0, 65536);
ds_grid_set(dg_items, _i, 1, 20);
ds_grid_set(dg_items, _i, 2, _y2);
ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
ds_grid_set(dg_items, _i, 4, _PI_ITEM);
ITM_MIRR_IDX = ++_i;
ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
ds_grid_set(dg_items, _i, 0, 131072);
ds_grid_set(dg_items, _i, 1, 36);
ds_grid_set(dg_items, _i, 2, _y2);
ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
ds_grid_set(dg_items, _i, 4, _PI_ITEM);
ITM_TRPH_IDX = ++_i;
ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
ds_grid_set(dg_items, _i, 0, 262144);
ds_grid_set(dg_items, _i, 1, (Window_CLMS_DEF >> 1) << 3);
ds_grid_set(dg_items, _i, 2, _y2);
ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
ds_grid_set(dg_items, _i, 4, _PI_ITEM);
ITM_MEDI_IDX = ++_i;
ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
ds_grid_set(dg_items, _i, 0, 524288);
ds_grid_set(dg_items, _i, 1, 20 + ((Window_CLMS_DEF >> 1) << 3));
ds_grid_set(dg_items, _i, 2, _y2);
ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
ds_grid_set(dg_items, _i, 4, val(ds_map_find_value(g.dm_ITEM, hex_str(524288) + "_pal_idx"), global.PI_MOB_ORG));
ITM_CHLD_IDX = ++_i;
ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
ds_grid_set(dg_items, _i, 0, 1048576);
ds_grid_set(dg_items, _i, 1, 36 + ((Window_CLMS_DEF >> 1) << 3) + 1);
ds_grid_set(dg_items, _i, 2, _y2);
ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
ds_grid_set(dg_items, _i, 4, _PI_ITEM);
switch (POSITIONING_VER)
{
    case 1:
        ITM_BTL1_IDX = ++_i;
        ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
        ds_grid_set(dg_items, _i, 0, 2097152);
        ds_grid_set(dg_items, _i, 1, 96);
        ds_grid_set(dg_items, _i, 2, _y2);
        ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
        ds_grid_set(dg_items, _i, 4, global.PI_MOB_RED);
        ITM_BTL1_SPR1 = ds_grid_get(dg_items, ITM_BTL1_IDX, 3);
        ITM_BTL1_SPR2 = 512;
        break;
    case 2:
        ITM_BTL1_IDX = ++_i;
        ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
        ds_grid_set(dg_items, _i, 0, 2097152);
        ds_grid_set(dg_items, _i, 1, 96);
        ds_grid_set(dg_items, _i, 2, _y2);
        ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
        ds_grid_set(dg_items, _i, 4, global.PI_MOB_RED);
        ITM_BTL1_SPR1 = ds_grid_get(dg_items, ITM_BTL1_IDX, 3);
        ITM_BTL1_SPR2 = 512;
        break;
    case 3:
        ITM_BTL1_IDX = ++_i;
        ds_grid_resize(dg_items, _i + 1, _GRID_HEIGHT);
        ds_grid_set(dg_items, _i, 0, 2097152);
        ds_grid_set(dg_items, _i, 1, 95);
        ds_grid_set(dg_items, _i, 2, 127);
        ds_grid_set(dg_items, _i, 3, val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(ds_grid_get(dg_items, _i, 0))) + "_Sprite"), _SPR_ERROR));
        ds_grid_set(dg_items, _i, 4, global.PI_MOB_RED);
        ITM_BTL1_SPR1 = ds_grid_get(dg_items, ITM_BTL1_IDX, 3);
        ITM_BTL1_SPR2 = 512;
        break;
}
switch (POSITIONING_VER)
{
    case 1:
        ds_grid_set(dg_items, bitNum(1) - 1, 2, ds_grid_get(dg_items, bitNum(1) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(4) - 1, 2, ds_grid_get(dg_items, bitNum(4) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(8) - 1, 2, ds_grid_get(dg_items, bitNum(8) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(16) - 1, 2, ds_grid_get(dg_items, bitNum(16) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(32) - 1, 2, ds_grid_get(dg_items, bitNum(32) - 1, 2) + -2);
        ds_grid_set(dg_items, bitNum(64) - 1, 2, ds_grid_get(dg_items, bitNum(64) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(8192) - 1, 2, ds_grid_get(dg_items, bitNum(8192) - 1, 2) + -3);
        ds_grid_set(dg_items, bitNum(128) - 1, 2, ds_grid_get(dg_items, bitNum(128) - 1, 2) + -1);
        ds_grid_set(dg_items, bitNum(512) - 1, 2, ds_grid_get(dg_items, bitNum(512) - 1, 2) + -1);
        break;
    case 2:
        ds_grid_set(dg_items, bitNum(8192) - 1, 2, ds_grid_get(dg_items, bitNum(8192) - 1, 2) + -3);
        break;
    case 3:
        ds_grid_set(dg_items, bitNum(8192) - 1, 2, ds_grid_get(dg_items, bitNum(8192) - 1, 2) + -3);
        ds_grid_set(dg_items, bitNum(512) - 1, 1, 96);
        ds_grid_set(dg_items, bitNum(512) - 1, 2, 70);
        break;
}
ds_grid_set(dg_items, bitNum(256) - 1, 4, global.PI_MOB_RED);
Feather_can_draw = 0;
Feather_SPRITE = 458;
Feather_pi = global.PI_GUI2;
Feather_x = 0;
Feather_y = 0;
Crystals_can_draw = 0;
SPR_CRYSTAL1 = 550;
SPR_CRYSTAL2 = 549;
SPR_CRYSTAL_H_ = sprite_get_height(SPR_CRYSTAL1) >> 1;
Crystals_PAD1 = 16;
switch (POSITIONING_VER)
{
    case 1:
        Crystals_Y = 101;
        break;
    case 2:
        Crystals_Y = 100;
        break;
    case 3:
        Crystals_Y = 100;
        break;
}
Crystals_x = 0;
Crystals_y = 0;
LifeDolls_can_draw = 0;
LifeDolls_SPRITE = val(ds_map_find_value(g.dm_ITEM, object_get_name(ItmG0) + "01" + "_Sprite"), 466);
LifeDolls_pi = global.PI_PC1;
LifeDolls_count = 0;
switch (POSITIONING_VER)
{
    case 1:
        Dolls_X = 52;
        Dolls_Y = 129;
        Dolls_PAD = 14;
        break;
    case 2:
        Dolls_X = 52;
        Dolls_Y = 127;
        Dolls_PAD = 14;
        break;
    case 3:
        Dolls_X = 52;
        Dolls_Y = 127;
        Dolls_PAD = 14;
        break;
}
LifeDolls_x = 0;
LifeDolls_y = 0;
switch (POSITIONING_VER)
{
    case 1:
        _y1 = 149;
        break;
    case 2:
        _y1 = 148;
        break;
    case 3:
        _y1 = 148;
        break;
}
AllKey_can_draw = 0;
AllKey_SPRITE = val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(4194304)) + "_Sprite"), 445);
switch (POSITIONING_VER)
{
    case 1:
        AllKey_X = 95;
        AllKey_Y = 129;
        break;
    case 2:
        AllKey_X = 95;
        AllKey_Y = 127;
        break;
    case 3:
        AllKey_X = 26;
        AllKey_Y = 39;
        break;
}
AllKey_x = 0;
AllKey_y = 0;
switch (POSITIONING_VER)
{
    case 1:
        TreasureMap1_XOFF = 52;
        TreasureMap1_YOFF = _y1;
        Maps_PAD = 2;
        break;
    case 2:
        TreasureMap1_XOFF = 52;
        TreasureMap1_YOFF = _y1;
        Maps_PAD = 2;
        break;
    case 3:
        TreasureMap1_XOFF = 52;
        TreasureMap1_YOFF = _y1;
        Maps_PAD = 2;
        break;
}
TreasureMap1_can_draw = 0;
TreasureMap1_SPRITE = val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(8388608)) + "_Sprite"), 447);
TreasureMap1_x = 0;
TreasureMap1_y = 0;
TreasureMap2_can_draw = 0;
TreasureMap2_SPRITE = val(ds_map_find_value(g.dm_ITEM, hex_str(bitNum(16777216)) + "_Sprite"), 448);
TreasureMap2_XOFF = TreasureMap1_XOFF + 8 + Maps_PAD;
TreasureMap2_YOFF = TreasureMap1_YOFF;
TreasureMap2_x = 0;
TreasureMap2_y = 0;
switch (POSITIONING_VER)
{
    case 1:
        Containers_X = 78;
        Containers_Y = _y1;
        Containers_PAD = 1;
        break;
    case 2:
        Containers_X = 78;
        Containers_Y = _y1;
        Containers_PAD = 1;
        break;
    case 3:
        Containers_X = 78;
        Containers_Y = _y1;
        Containers_PAD = 1;
        break;
}
ContainerPiece_count_hp = 0;
ContainerPiece_count_mp = 0;
ContainerHP_can_draw = 0;
ContainerHP_sprite = 0;
ContainerHP_x = 0;
ContainerHP_y = 0;
ContainerMP_can_draw = 0;
ContainerMP_sprite = 0;
ContainerMP_x = 0;
ContainerMP_y = 0;
MapArea_W = MapPaper_CLMS << 3;
MapArea_H = MapPaper_ROWS << 3;
MapArea_w = 0;
MapArea_h = 0;
MapArea_xl = 0;
MapArea_yt = 0;
MapPaper_PAD1 = 2;
MapPaper_w = 0;
MapPaper_h = 0;
MapPaper_xl = 0;
MapPaper_yt = 0;
MapTears_srf = 0;
MapTearsSurf_xl = 0;
MapTearsSurf_yt = 0;
MapTearsDraw_xl = 0;
MapTearsDraw_yt = 0;
map_anim_idx = 0;
dl_map_anim_data = ds_list_create();
ds_list_add(dl_map_anim_data, 0, 2, 6, 11, 16, 20, 24, 27, 30, 32, 32);
var _clms = MapPaper_CLMS;
var _rows = MapPaper_ROWS;
dg_map_edge = ds_grid_create(_clms, _rows);
ds_grid_clear(dg_map_edge, -1);
var _clm = 0;
var _row = _rows - 1;
ds_grid_set(dg_map_edge, _clm, 1, 65);
ds_grid_set(dg_map_edge, _clm, 4, 195);
ds_grid_set(dg_map_edge, _clm, 6, 193);
ds_grid_set(dg_map_edge, _clm, 8, 67);
ds_grid_set(dg_map_edge, _clm, 11, 67);
ds_grid_set(dg_map_edge, _clm, 15, 67);
_clm++;
ds_grid_set(dg_map_edge, 1, _row, 192);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
ds_grid_set(dg_map_edge, _clm, _row, 130);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 2);
_clm++;
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 64);
ds_grid_set(dg_map_edge, _clm, _row, 130);
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 64);
ds_grid_set(dg_map_edge, _clm, _row, 130);
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
_clm++;
_clm++;
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 0);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 254);
ds_grid_set(dg_map_edge, _clm, 1, 70);
_clm++;
ds_grid_set(dg_map_edge, _clm, 0, 2);
ds_grid_set(dg_map_edge, _clm, _row, 192);
_clm++;
ds_grid_set(dg_map_edge, _clm, 13, 133);
ds_grid_set(dg_map_edge, _clm, _row, 130);
_clm++;
ds_grid_set(dg_map_edge, _clm, 1, 131);
ds_grid_set(dg_map_edge, _clm, 4, 3);
ds_grid_set(dg_map_edge, _clm, 5, 129);
ds_grid_set(dg_map_edge, _clm, 9, 3);
ds_grid_set(dg_map_edge, _clm, 12, 131);
ds_grid_set(dg_map_edge, _clm, 13, 254);
ds_grid_set(dg_map_edge, _clm, 14, 129);
ds_grid_set(dg_map_edge, _clm, 16, 1);
DUNGEON_MAP_ROWS_DEFAULT = 9;
dg_dngn_map = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_a = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_1 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_1_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_2 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_2_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_3 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_3_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_4 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_4_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_5 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_5_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_6 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_6_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_7 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_7_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_8 = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
dg_dngn_map_8_DEFAULT = ds_grid_create(0, DUNGEON_MAP_ROWS_DEFAULT);
Overworld8x8_USE_TILES = 1;
map_is_opening = 0;
TerrainDrawArea_CLMS = MapPaper_CLMS - 2;
TerrainDrawArea_ROWS = MapPaper_ROWS - 2;
TerrainDrawArea_W = TerrainDrawArea_CLMS << 3;
TerrainDrawArea_H = TerrainDrawArea_ROWS << 3;
TerrainTile_CLMS = TerrainDrawArea_CLMS;
TerrainTile_CLMS++;
TerrainTile_ROWS = TerrainDrawArea_ROWS;
TerrainTile_ROWS++;
TerrainSurf_W = TerrainTile_CLMS << 3;
TerrainSurf_H = TerrainTile_ROWS << 3;
TerrainSurfDraw_X_MIN = (TerrainSurf_W - TerrainDrawArea_W) >> 1;
TerrainSurfDraw_X_MAX = TerrainSurfDraw_X_MIN + TerrainDrawArea_W;
TerrainSurfDraw_Y_MIN = (TerrainSurf_H - TerrainDrawArea_H) >> 1;
TerrainSurfDraw_Y_MAX = TerrainSurfDraw_Y_MIN + TerrainDrawArea_H;
terrain_tile_xl_base = 0;
terrain_tile_yt_base = 0;
terrain_draw_area_xl = 0;
terrain_draw_area_xr = 0;
terrain_draw_area_yt = 0;
terrain_draw_area_yb = 0;
tsrc_grid_clm_base = 0;
tsrc_grid_row_base = 0;
dg_terrain_surf = ds_grid_create(2, 8);
current_terrain_surf_idx = 0;
var _TS1_IDX_ = hex_str(ds_list_find_index(g.dl_tileset, 37));
var _TS2_IDX_ = hex_str(ds_list_find_index(g.dl_tileset, 41));
_i = 248;
var _TSRC_SOLID_BLUE1 = _i++;
var _TSRC_SOLID_BLUE2 = _i++;
var _TSRC_SOLID_BEIGE1 = _i++;
var _TSRC_SOLID_PINK1 = _i++;
var _TSRC_SOLID_ORANGE1 = _i++;
var _TSRC_SOLID_GREEN1 = _i++;
var _TSRC_SOLID_GREEN2 = _i++;
var _TSRC_FIELD1 = 32;
var _TSRC_MOUNTAIN1 = 40;
var _TSRC_DESERT1 = 48;
var _TSRC_DESERT2 = _TSRC_DESERT1 + 1;
var _TSRC_SWAMP1 = 64;
var _TSRC_VOLCANO1 = 80;
var _TSRC_CEMETERY1 = 96;
var _TSRC_CEMETERY2 = _TSRC_CEMETERY1 + 1;
var _TSRC_BEACH1 = 112;
var _TSRC_BEACH2 = _TSRC_BEACH1 + 1;
var _TSRC_WATER_SHALLOW1 = 128;
var _TSRC_WATER_DEEP1 = _TSRC_WATER_SHALLOW1 + 1;
var _TSRC_SHOALS1 = 121;
var _TSRC_SHOALS2 = _TSRC_SHOALS1 + 1;
var _TSRC_PATH1 = 240;
var _TSRC_PATH2 = _TSRC_PATH1 + 1;
var _TSRC_PATH3 = _TSRC_PATH2 + 1;
var _TSRC_BRIDGE1 = 212;
var _TSRC_BRIDGE2 = _TSRC_BRIDGE1 + 1;
var _TSRC_BOULDER1 = 224;
var _TSRC_DUNGEON1 = 176;
var _TSRC_CASTLE1 = _TSRC_DUNGEON1;
var _TSRC_TOWN1 = 184;
var _TSRC_TOWN2 = _TSRC_TOWN1 + 1;
var _TSRC_TOWN3 = _TSRC_TOWN2 + 1;
var _TSRC_HOUSE1 = _TSRC_TOWN1;
var _TSRC_HOUSE2 = _TSRC_TOWN2;
var _TSRC_HOUSE3 = _TSRC_TOWN3;
var _TSRC_CAVE1 = 216;
var _TSRC_HOLE1 = 200;
var _TSRC_MONSTER1 = 232;
dm_terrain = ds_map_create();
var _dk = "_TSRC_16x16_to_8x8__Layer1";
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(48), _TSRC_SOLID_GREEN1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(49), _TSRC_SOLID_GREEN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(50), _TSRC_SOLID_GREEN1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(51), _TSRC_SOLID_GREEN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(52), _TSRC_SOLID_BLUE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(53), _TSRC_SOLID_BLUE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(8), _TSRC_SHOALS2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(10), _TSRC_SHOALS1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(36), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(37), _TSRC_DESERT2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(38), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(64), _TSRC_BEACH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(65), _TSRC_BEACH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(66), _TSRC_BEACH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(67), _TSRC_BEACH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(32), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(33), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(34), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(35), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(40), _TSRC_VOLCANO1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(56), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(57), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(58), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(44), _TSRC_CEMETERY1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(45), _TSRC_CEMETERY1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(46), _TSRC_CEMETERY1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(47), _TSRC_CEMETERY2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(240), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(212), _TSRC_PATH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(213), _TSRC_PATH3);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(192), _TSRC_CAVE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(193), _TSRC_CAVE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(194), _TSRC_CAVE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(200), _TSRC_HOLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(96), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(97), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(98), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(99), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(100), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(101), _TSRC_SOLID_BLUE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(102), _TSRC_VOLCANO1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(103), _TSRC_SOLID_BLUE2);
ds_map_set(dm_terrain, _dk + _TS2_IDX_ + hex_str(248), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS2_IDX_ + hex_str(249), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(16), _TSRC_MOUNTAIN1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(178), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(179), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(180), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(181), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(182), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(183), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(184), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(185), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(186), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(187), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(188), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(189), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(190), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(191), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(168), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(169), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(174), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(175), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(176), _TSRC_BRIDGE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(177), _TSRC_BRIDGE2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(112), _TSRC_BEACH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(113), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(114), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(115), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(232), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(233), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(234), _TSRC_PATH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(235), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(120), _TSRC_BEACH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(236), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(237), _TSRC_PATH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(238), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(239), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(144), _TSRC_PATH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(145), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(146), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(147), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(148), _TSRC_WATER_SHALLOW1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(149), _TSRC_VOLCANO1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(152), _TSRC_PATH3);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(153), _TSRC_PATH3);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(224), _TSRC_PATH1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(160), _TSRC_PATH2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(161), _TSRC_DESERT1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(162), _TSRC_FIELD1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(163), _TSRC_SWAMP1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(164), _TSRC_WATER_SHALLOW1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(165), _TSRC_VOLCANO1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(225), _TSRC_PATH1);
_dk = "_TSRC_16x16_to_8x8__Layer2";
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(144), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(145), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(146), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(147), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(148), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(149), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(152), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(153), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(224), _TSRC_DUNGEON1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(160), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(161), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(162), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(163), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(164), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(165), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(225), _TSRC_CASTLE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(112), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(113), _TSRC_TOWN1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(114), _TSRC_TOWN3);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(115), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(232), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(233), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(234), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(235), _TSRC_TOWN2);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(120), _TSRC_HOUSE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(236), _TSRC_HOUSE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(237), _TSRC_HOUSE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(238), _TSRC_HOUSE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(239), _TSRC_HOUSE1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(96), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(97), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(98), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(99), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(100), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(101), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(102), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS1_IDX_ + hex_str(103), _TSRC_BOULDER1);
ds_map_set(dm_terrain, _dk + _TS2_IDX_ + hex_str(248), _TSRC_MONSTER1);
ds_map_set(dm_terrain, _dk + _TS2_IDX_ + hex_str(249), _TSRC_MONSTER1);
MenuMapPC_can_draw = 0;
MenuMapPC_use_sprite_sheet = 0;
MenuMapPC_OW_sprite = 0;
MenuMapPC_OW_sprite_image_idx = 0;
MenuMapPC_DUNGEON_SPRITE = 672;
MenuMapPC_sprite_w = 0;
MenuMapPC_sprite_h = 0;
MenuMapPC_sheet_x = 0;
MenuMapPC_sheet_y = 0;
MenuMapPC_x = 0;
MenuMapPC_y = 0;
MenuMap_srf = 0;
show_debug_message("PauseMenu_Create() END. " + string(current_time - _START_TIME));
show_debug_message("");
