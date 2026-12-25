var _TERRAIN_SURF_COUNT = ds_grid_width(dg_terrain_surf);
drawX = get_menu_x();
drawY = viewYT() + Y_BASE;
canDrawSections = g.menu_built_count;
var _ST_CURR = state & 3;
var _ST_PREV = (state >> 4) & 3;
canDrawSpells = _ST_CURR == state_SPELL || (_ST_PREV == state_SPELL && g.menu_state < 5 && _ST_CURR != state_ITEM);
canDrawItems = _ST_CURR == state_ITEM || (_ST_PREV == state_ITEM && g.menu_state < 5 && _ST_CURR != state_SPELL);
map_is_opening = 0;
paper_drawn_clms = 0;
paper_drawn_rows = 0;
terrain_draw_area_w = 0;
terrain_draw_area_h = 0;
terrain_tile_xl_base = 0;
terrain_tile_yt_base = 0;
terrain_draw_area_xl = 0;
terrain_draw_area_xr = 0;
terrain_draw_area_yt = 0;
terrain_draw_area_yb = 0;
tsrc_grid_clm_base = 0;
tsrc_grid_row_base = 0;
Window_extra_draw_clms = 0;
Window_extra_draw_clms_w = 0;
MapArea_xl = 0;
MapArea_yt = 0;
MapArea_w = 0;
MapArea_h = 0;
MapPaper_xl = 0;
MapPaper_yt = 0;
MapPaper_w = 0;
MapPaper_h = 0;
Window_draw_data_state = _ST_CURR;
if (_ST_CURR == state_MAP && g.menu_state >= 5)
{
    Window_draw_data_state = state_MAP;
}
else if (_ST_CURR == state_MAP && _ST_PREV && g.menu_state == 4)
{
    Window_draw_data_state = _ST_PREV;
}
if (!Window_draw_data_state)
{
    Window_draw_data_state = state_SPELL;
}
if (canDrawSections > ANIM_FRAMES_DEF)
{
    drawX -= ((canDrawSections - ANIM_FRAMES_DEF) << 4);
    var _IDX_LAST = ds_list_size(dl_map_anim_data) - 1;
    Window_extra_draw_clms = (canDrawSections - ANIM_FRAMES_DEF) << 1;
    if (g.menu_state == 5)
    {
        map_anim_idx = _IDX_LAST;
    }
    else
    {
        map_anim_idx = clamp((Window_extra_draw_clms >> 1) - 1, 0, _IDX_LAST);
    }
    paper_drawn_clms = ds_list_find_value(dl_map_anim_data, map_anim_idx);
    paper_drawn_rows = MapPaper_ROWS;
    MapArea_w = paper_drawn_clms << 3;
    MapArea_h = MapPaper_ROWS << 3;
    MapArea_xl = drawX;
    MapArea_xl += 8;
    MapArea_yt = drawY;
    MapArea_yt += 8;
    MapPaper_w = MapArea_w - (MapPaper_PAD1 << 1);
    MapPaper_h = MapArea_h - (MapPaper_PAD1 << 1);
    MapPaper_xl = MapPaper_PAD1;
    MapPaper_yt = MapPaper_PAD1;
    MapTearsSurf_xl = MapArea_W;
    MapTearsSurf_xl -= MapPaper_PAD1;
    MapTearsSurf_xl -= MapPaper_w;
    MapTearsSurf_yt = MapArea_H;
    MapTearsSurf_yt -= MapPaper_PAD1;
    MapTearsSurf_yt -= MapPaper_h;
    MapTearsDraw_xl = MapPaper_xl;
    MapTearsDraw_yt = MapPaper_yt;
    map_is_opening = paper_drawn_clms && paper_drawn_clms < MapPaper_CLMS;
    current_terrain_surf_idx = !(g.counter0 & 64);
    terrain_tile_xl_base = MapArea_xl;
    terrain_tile_xl_base += (paper_drawn_clms << 3);
    terrain_tile_xl_base -= (MapPaper_CLMS << 3);
    terrain_tile_xl_base += 8;
    terrain_tile_xl_base -= 4;
    terrain_tile_yt_base = MapArea_yt;
    terrain_tile_yt_base += (paper_drawn_rows << 3);
    terrain_tile_yt_base -= (MapPaper_ROWS << 3);
    terrain_tile_yt_base += 8;
    terrain_tile_yt_base -= 4;
    terrain_draw_area_xl = MapArea_xl;
    terrain_draw_area_xl += 8;
    terrain_draw_area_xl -= (4 * map_is_opening);
    terrain_draw_area_xr = MapArea_xl;
    terrain_draw_area_xr += (paper_drawn_clms << 3);
    terrain_draw_area_xr -= 8;
    terrain_draw_area_yt = MapArea_yt;
    terrain_draw_area_yt += 8;
    terrain_draw_area_yb = MapArea_yt;
    terrain_draw_area_yb += (paper_drawn_rows << 3);
    terrain_draw_area_yb -= 8;
    for (_i = 0; _i < _TERRAIN_SURF_COUNT; _i++)
    {
        ds_grid_set(dg_terrain_surf, _i, 1, terrain_draw_area_xl - MapArea_xl);
        ds_grid_set(dg_terrain_surf, _i, 2, terrain_draw_area_yt - MapArea_yt);
        ds_grid_set(dg_terrain_surf, _i, 3, terrain_draw_area_xr - terrain_draw_area_xl);
        ds_grid_set(dg_terrain_surf, _i, 4, terrain_draw_area_yb - terrain_draw_area_yt);
        ds_grid_set(dg_terrain_surf, _i, 5, TerrainSurfDraw_X_MAX - ds_grid_get(dg_terrain_surf, _i, 3));
        ds_grid_set(dg_terrain_surf, _i, 6, TerrainSurfDraw_Y_MAX - ds_grid_get(dg_terrain_surf, _i, 4));
    }
}
var _will_refresh_terrain_data = 0;
if (g.menu_state == 1)
{
    _will_refresh_terrain_data = 1;
}
else
{
    for (_i = 0; _i < _TERRAIN_SURF_COUNT; _i++)
    {
        if (!surface_exists(ds_grid_get(dg_terrain_surf, _i, 0)))
        {
            _will_refresh_terrain_data = 1;
            break;
        }
    }
}
if (_will_refresh_terrain_data)
{
    for (_i = 0; _i < _TERRAIN_SURF_COUNT; _i++)
    {
        if (surface_exists(ds_grid_get(dg_terrain_surf, _i, 0)))
        {
            surface_free(ds_grid_get(dg_terrain_surf, _i, 0));
        }
    }
    var _TSRC_ERROR = 255;
    var _TILE_COUNT = TerrainTile_CLMS * TerrainTile_ROWS;
    var _dg_tile_data = ds_grid_create(_TILE_COUNT, 8);
    var _owrc = val(ds_map_find_value(g.dm_rm, g.rm_name + "_OWRC"), global.OVERWORLD.pcrc_map);
    _owrc = val(ds_map_find_value(f.dm_rando, g.rm_name + "_OWRC"), _owrc);
    tsrc_grid_clm_base = ((_owrc >> 0) & 255) - (TerrainTile_CLMS >> 1);
    tsrc_grid_row_base = ((_owrc >> 8) & 255) - (TerrainTile_ROWS >> 1);
    for (_i = 0; _i < _TERRAIN_SURF_COUNT; _i++)
    {
        ds_grid_clear(_dg_tile_data, 0);
        for (var _j = 0; _j < _TILE_COUNT; _j++)
        {
            var _clm = _j div TerrainTile_ROWS;
            var _row = _j % TerrainTile_ROWS;
            ds_grid_set(_dg_tile_data, _j, 0, _clm << 3);
            ds_grid_set(_dg_tile_data, _j, 1, _row << 3);
            var _grid_clm = tsrc_grid_clm_base + _clm;
            var _grid_row = tsrc_grid_row_base + _row;
            _owrc = (_grid_row << 8) | _grid_clm;
            var _tile_data = ds_grid_get(global.OVERWORLD.dg_tsrc, _grid_clm, _grid_row);
            var _tsrc1 = _tile_data & 255;
            var _tsrc2 = -1;
            var _tsrc3 = -1;
            if (_tile_data == global.OVERWORLD.TSRC_WATER01 || _tile_data == global.OVERWORLD.TSRC_WATER02)
            {
                if (_tile_data == global.OVERWORLD.TSRC_WATER01)
                {
                    _tsrc2 = 130;
                }
                else
                {
                    _tsrc2 = 134;
                }
                _tsrc2 += (_grid_clm & 1);
                _tsrc2 += (!(_i & 1) << 1);
                _tsrc2 += ((_grid_row & 1) << 4);
            }
            else
            {
                _tsrc2 = val(ds_map_find_value(dm_terrain, "_TSRC_16x16_to_8x8__Layer1" + hex_str(_tile_data)), -1);
            }
            if (_tsrc2 != -1)
            {
                _tsrc3 = val(ds_map_find_value(dm_terrain, "_TSRC_16x16_to_8x8__Layer2" + hex_str(_tile_data)), -1);
                if (_tsrc3 == 232)
                {
                    _tsrc3 += (_i & 1);
                }
                else if (_tsrc3 == -1)
                {
                    var _tsrc4 = -1;
                    if (_tsrc1 == 48 || _tsrc1 == 49 || _tsrc1 == 50 || _tsrc1 == 51 || _tsrc1 == 52 || _tsrc1 == 53)
                    {
                        _tsrc4 = _tsrc1;
                        var _tsrcA = ds_grid_get(global.OVERWORLD.dg_tsrc, _grid_clm - 1, _grid_row) & 255;
                        if (_tsrcA == 48 || _tsrcA == 49 || _tsrcA == 50 || _tsrcA == 51 || _tsrcA == 52 || _tsrcA == 53)
                        {
                            _tsrc3 = 0;
                        }
                        else
                        {
                            _tsrc3 = 1;
                        }
                    }
                    else
                    {
                        var _tsrcA = ds_grid_get(global.OVERWORLD.dg_tsrc, _grid_clm - 1, _grid_row) & 255;
                        var _is_treeA = isVal(_tsrcA, 48, 49, 50, 51, 52, 53);
                        var _tsrcB = ds_grid_get(global.OVERWORLD.dg_tsrc, _grid_clm, _grid_row + 1) & 255;
                        var _is_treeB = isVal(_tsrcB, 48, 49, 50, 51, 52, 53);
                        if (_is_treeA || _is_treeB)
                        {
                            if (_is_treeA && _is_treeB)
                            {
                                _tsrc4 = _tsrcA;
                                _tsrc3 = 7;
                            }
                            else if (_is_treeA)
                            {
                                _tsrc4 = _tsrcA;
                                _tsrc3 = 6;
                            }
                            else
                            {
                                _tsrc4 = _tsrcB;
                                _tsrc3 = 5;
                            }
                        }
                    }
                    if (_tsrc3 != -1 && _tsrc4 != -1)
                    {
                        if (_tsrc4 == 49 || _tsrc4 == 53 || _tsrc4 == 50 || _tsrc4 == 51)
                        {
                            if (_tsrc4 == 49 || _tsrc4 == 53)
                            {
                                _tsrc3 += 16;
                            }
                            else
                            {
                                _tsrc3 += 8;
                            }
                        }
                    }
                }
            }
            if (_tsrc2 != -1)
            {
                ds_grid_set(_dg_tile_data, _j, 2, 38);
                ds_grid_set(_dg_tile_data, _j, 3, ((_tsrc2 >> 0) & 15) << 3);
                ds_grid_set(_dg_tile_data, _j, 4, ((_tsrc2 >> 4) & 15) << 3);
            }
            if (_tsrc3 != -1)
            {
                ds_grid_set(_dg_tile_data, _j, 5, 38);
                ds_grid_set(_dg_tile_data, _j, 6, ((_tsrc3 >> 0) & 15) << 3);
                ds_grid_set(_dg_tile_data, _j, 7, ((_tsrc3 >> 4) & 15) << 3);
            }
        }
        ds_grid_set(dg_terrain_surf, _i, 7, ds_grid_write(_dg_tile_data));
    }
    ds_grid_destroy(_dg_tile_data);
    _dg_tile_data = undefined;
}
if (!surface_exists(MenuMap_srf))
{
    MenuMap_srf = surface_create(1, 1);
}
if (MapArea_w && MapArea_h)
{
    surface_resize(MenuMap_srf, MapArea_w, MapArea_h);
}
Window_w = Window_W0;
Window_w += (Window_extra_draw_clms << 3);
var _SECTIONS = clamp(canDrawSections, 1, ANIM_FRAMES_DEF);
Window_h = _SECTIONS << 1;
Window_h += (ds_grid_get(dg_win_tdata_spl, _SECTIONS - 1, dg_tdata_H - 1) != 0);
Window_h = Window_h << 3;
Window_vertical_draw_section_count = clamp(canDrawSections, 1, ANIM_FRAMES_DEF);
Window_xl0 = get_menu_x();
Window_xl = drawX;
Window_xr = Window_xl0 + Window_W0;
Window_yt = drawY;
Window_yb = drawY + Window_h;
Window_filler_clms = max(0, Window_extra_draw_clms - 2);
Window_extra_draw_clms_w = 1;
Window_extra_draw_clms_w += Window_filler_clms;
Window_extra_draw_clms_w += 1;
Window_extra_draw_clms_w = Window_extra_draw_clms_w << 3;
MenuFrameSeparator1_can_draw = Window_extra_draw_clms != 0;
var _w0;
if (MenuFrameSeparator1_can_draw)
{
    _w0 = MenuFrameSeparator1_W;
}
else
{
    _w0 = 0;
}
switch (Window_draw_data_state)
{
    case state_SPELL:
        MenuFrameMain_w = MenuFrame_srf_SPELL_W;
        break;
    case state_ITEM:
        MenuFrameMain_w = MenuFrame_srf_ITEM_W;
        break;
    case state_MAP:
        MenuFrameMain_w = MenuFrame_srf_MAP_W;
        break;
}
MenuFrameMain_srf_xl = MenuFrameMain_w - Window_W0;
MenuFrameMain_srf_xl += _w0;
MenuFrameMain_w -= _w0;
MenuFrameMain_xl = Window_xl0 + _w0;
MenuFrameMain_yt = drawY;
Items_Bar1_can_draw = (drawY + ITEMS_BAR1_Y + 4) < Window_yb;
Items_Bar1_x = Window_xl0 + Items_Bar1_XOFF;
Items_Bar1_y = drawY + Items_Bar1_YOFF;
Items_Bar2_can_draw = (drawY + ITEMS_BAR2_Y + 2) < Window_yb;
Items_Bar2_x = Window_xl0 + Items_Bar2_XOFF;
Items_Bar2_y = drawY + Items_Bar2_YOFF;
Items_Bar3_can_draw = (drawY + ITEMS_BAR3_Y + 3) < Window_yb;
Items_Bar3_x = Window_xl0 + Items_Bar3_XOFF;
Items_Bar3_y = drawY + Items_Bar3_YOFF;
MenuNav_can_draw = (Window_vertical_draw_section_count - 1) == (ANIM_FRAMES_DEF - 1);
MenuNavL_text_can_draw = sign(state_dir) != -1;
MenuNavR_text_can_draw = sign(state_dir) != 1;
var _x = Window_xl0;
_x += (Window_W0 >> 1);
var _y = Window_yb - 12;
var _xl = _x - (MenuNav_FONT_W >> 1);
var _yt = _y - (MenuNav_FONT_H >> 1);
var _dist_x = 24;
_dist_x += (MenuNav_FONT_W >> 1);
MenuNavL_text = "B";
MenuNavL_text_xl = _xl - _dist_x;
MenuNavL_text_yt = _yt;
MenuNavR_text = "A";
MenuNavR_text_xl = _xl + _dist_x;
MenuNavR_text_yt = _yt;
switch (_ST_CURR)
{
    default:
        MenuNavL_sprite = SPR_ICON_MAP;
        MenuNavR_sprite = SPR_ICON_ITM;
        break;
    case state_ITEM:
        MenuNavL_sprite = SPR_ICON_SPL;
        MenuNavR_sprite = SPR_ICON_MAP;
        break;
    case state_MAP:
        MenuNavL_sprite = SPR_ICON_ITM;
        MenuNavR_sprite = SPR_ICON_SPL;
        break;
}
_dist_x = 40;
MenuNavL_sprite_x = _x - _dist_x;
MenuNavL_sprite_y = _y;
MenuNavR_sprite_x = _x + _dist_x;
MenuNavR_sprite_y = _y;
AreaName_can_draw = _ST_CURR == state_MAP && map_anim_idx == (ds_list_size(dl_map_anim_data) - 1);
if (AreaName_can_draw)
{
    AreaName_text = MapAreaName;
    AreaName_xl = drawX;
    AreaName_xl += 8;
    AreaName_xl += ((Window_xl0 - AreaName_xl) >> 1);
    AreaName_xl -= ((string_length(AreaName_text) * AreaName_FONT_W) >> 1);
    AreaName_yt = Window_yb - 16;
}
var _amt = 0;
WindowBackground_can_draw = 1;
WindowBackground_color = global.BackgroundColor_scene;
WindowBackground_alpha = 1;
switch (0)
{
    case 1:
        _amt = 2;
        WindowBackground_color = p.C_BLK1;
        WindowBackground_alpha = 0.7;
        break;
    case 2:
        _amt = 2;
        WindowBackground_alpha = 0.85;
        break;
}
WindowBackground_w = Window_w - (_amt << 1);
WindowBackground_h = Window_h - (_amt << 1);
WindowBackground_xl = drawX + _amt;
WindowBackground_yt = drawY + _amt;
MainItems_can_draw = 0;
var _i = ds_grid_width(dg_items) - 1;
while (_i >= 0)
{
    ds_grid_set(dg_items, _i, 5, 0);
    var _bit = ds_grid_get(dg_items, _i, 0);
    if (f.items & _bit)
    {
        if ((_bit != 512 && _bit != 2097152) || f.quest_num > 1)
        {
            _y = drawY + ds_grid_get(dg_items, _i, 2);
            if ((_y + 8) < Window_yb)
            {
                MainItems_can_draw = 1;
                ds_grid_set(dg_items, _i, 5, 1);
            }
        }
    }
    _i--;
}
ds_grid_set(dg_items, bitNum(256) - 1, 3, ds_list_find_value(g.dl_Fairy_SPRITES, !(g.counter0 & 8)));
Feather_can_draw = (f.items & 134217728) != 0;
if (Feather_can_draw)
{
    if (g.DoubleJump_state)
    {
        Feather_pi = global.PI_MOB_ORG;
    }
    else
    {
        Feather_pi = global.PI_GUI2;
    }
    Feather_x = Window_xr - (Window_W0 >> 1);
    Feather_y = Window_yb - 12;
}
Crystals_x = Window_xl0 + Crystals_PAD1;
Crystals_y = drawY + Crystals_Y;
Crystals_can_draw = (Crystals_y + 8) < Window_yb;
Icons_can_draw = 0;
Icons_x = Window_xl0;
Icons_x += 8;
Icons_x += 3;
Icons_y = drawY + Icons_Y;
for (_i = 0; _i < Icons_COUNT; _i++)
{
    _y = Icons_y + (Icons_PAD * _i);
    ds_grid_set(dg_icons1, _i, 5, 0);
    if ((_y + sprite_get_height(ds_grid_get(dg_icons1, _i, 1))) < Window_yb)
    {
        Icons_can_draw = 1;
        ds_grid_set(dg_icons1, _i, 5, 1);
    }
}
LifeDolls_can_draw = LifeDolls_count != 0;
if (LifeDolls_can_draw)
{
    LifeDolls_x = Window_xl0 + Dolls_X;
    LifeDolls_y = drawY + Dolls_Y;
    LifeDolls_pi = global.PI_PC1;
    LifeDolls_can_draw &= ((LifeDolls_y + 8) < Window_yb);
}
AllKey_can_draw = (f.items & 4194304) != 0;
if (AllKey_can_draw)
{
    if (POSITIONING_VER == 3)
    {
        AllKey_x = Window_xl0 + AllKey_X;
        AllKey_y = drawY + AllKey_Y;
    }
    else if (f.quest_num == 1)
    {
        AllKey_x = Window_xl0 + 26;
        AllKey_y = drawY + ds_grid_get(dg_items, 9, 2);
    }
    else
    {
        AllKey_x = Window_xl0 + AllKey_X;
        AllKey_y = drawY + AllKey_Y;
    }
    AllKey_can_draw &= ((AllKey_y + 8) < Window_yb);
}
TreasureMap1_x = Window_xl0 + TreasureMap1_XOFF;
TreasureMap1_y = drawY + TreasureMap1_YOFF;
TreasureMap1_can_draw = f.items & 8388608 && (TreasureMap1_y + 8) < Window_yb;
TreasureMap2_x = Window_xl0 + TreasureMap2_XOFF;
TreasureMap2_y = drawY + TreasureMap2_YOFF;
TreasureMap2_can_draw = f.items & 16777216 && (TreasureMap2_y + 8) < Window_yb;
if (ContainerPiece_count_hp == f.CONT_PIECE_MAX_HP)
{
    ContainerHP_sprite = g.SPR_CONT_HP;
}
else
{
    ContainerHP_sprite = ds_list_find_value(g.dl_cont_spr_hp, ContainerPiece_count_hp % f.CONT_PIECE_PER_HP);
}
ContainerHP_x = Window_xl0 + Containers_X;
ContainerHP_y = drawY + Containers_Y;
ContainerHP_can_draw = (ContainerHP_y + 8) < Window_yb;
if (ContainerPiece_count_mp == f.CONT_PIECE_MAX_MP)
{
    ContainerMP_sprite = g.SPR_CONT_MP;
}
else
{
    ContainerMP_sprite = ds_list_find_value(g.dl_cont_spr_mp, ContainerPiece_count_mp % f.CONT_PIECE_PER_MP);
}
ContainerMP_x = ContainerHP_x + 16 + Containers_PAD;
ContainerMP_y = ContainerHP_y;
ContainerMP_can_draw = (ContainerMP_y + 8) < Window_yb;
MenuMapPC_can_draw = 0;
MenuMapPC_use_sprite_sheet = 0;
if (canDrawSections > ANIM_FRAMES_DEF && (map_anim_idx + 1) == ds_list_size(dl_map_anim_data))
{
    if (!g.dungeon_num)
    {
        var _w = MapPaper_CLMS << 3;
        var _h = MapArea_h;
        MenuMapPC_x = MapArea_xl + (_w >> 1) + global.OVERWORLD.PC_draw_XOFF;
        MenuMapPC_y = MapArea_yt + (_h >> 1) + global.OVERWORLD.PC_draw_YOFF;
        MenuMapPC_y += 1;
        var _frame_index = (g.rm_ow_dir & 1) << 2;
        _frame_index += (!global.pc.xScale << 1);
        _frame_index += ((g.rm_ow_dir & 2) * global.pc.xScale);
        _frame_index += sign((g.counter0 & 31) > 17);
        MenuMapPC_OW_sprite = global.pc.Skin_image;
        MenuMapPC_OW_sprite_image_idx = 96 | _frame_index;
        var _idx = val(ds_map_find_value(global.pc.dm_skins, "_Current_Idx"));
        if (val(ds_map_find_value(global.pc.dm_skins, hex_str(_idx) + "_source_is_file")))
        {
            MenuMapPC_use_sprite_sheet = 1;
            MenuMapPC_sprite_w = global.pc.Spritesheet_W;
            MenuMapPC_sprite_h = global.pc.Spritesheet_H;
            MenuMapPC_x -= (MenuMapPC_sprite_w >> 1);
            MenuMapPC_y -= (MenuMapPC_sprite_h >> 1);
            MenuMapPC_sheet_x = MenuMapPC_sprite_w * _frame_index;
            MenuMapPC_sheet_y = MenuMapPC_sprite_h * 14;
        }
        MenuMapPC_can_draw = 1;
    }
    else if (g.counter0 & 32)
    {
        var _x0 = MapArea_xl + 8;
        MenuMapPC_x = _x0;
        MenuMapPC_x += ((((dngn_map_pc_rc >> 0) & 255) + map_clm_off) << 3);
        MenuMapPC_x += DNGN_MAP_PC_SPR_WW_;
        var _y0 = MapArea_yt + 8;
        MenuMapPC_y = _y0;
        MenuMapPC_y += ((((dngn_map_pc_rc >> 8) & 255) + map_row_off) << 3);
        MenuMapPC_y += DNGN_MAP_PC_SPR_HH_;
        var _clm = (MenuMapPC_x - _x0) >> 3;
        var _row = (MenuMapPC_y - _y0) >> 3;
        if (is_in_grid(_clm, _row, MapDungeon_CLMS, MapDungeon_ROWS))
        {
            MenuMapPC_can_draw = 1;
        }
    }
}
