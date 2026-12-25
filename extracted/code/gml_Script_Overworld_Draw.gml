var _C1 = g.room_type == "C" && !exit_owrc;
var _A1 = g.room_type == "A" && g.PAUSE_MENU.canDrawSections > g.PAUSE_MENU.ANIM_FRAMES_DEF;
if (!_C1 && !_A1)
{
    exit;
}
if (!Pause_ALLOW_BUFFERING && g.overworld_paused)
{
    draw_text_(Pause_xl, Pause_yt, Pause_TEXT, Pause_FONT);
    exit;
}
var _DEBUG_ENC = 0;
var _SIGN_X = sign(move_x);
var _SIGN_Y = sign(move_y);
var _pc_clm = (pcrc >> 0) & 255;
var _pc_row = (pcrc >> 8) & 255;
var _ow_x = (_pc_clm << SHIFT) + (T_SIZE >> 1);
var _ow_y = (_pc_row << SHIFT) + (T_SIZE >> 1);
_ow_x -= DRAW_W_;
_ow_y -= DRAW_H_;
if (BootsTileIndicator_can_draw)
{
    BootsTileIndicator_can_draw = 0;
    Overworld_Draw_BootsTileHint();
}
if (HiddenExitIndicator_can_draw)
{
    HiddenExitIndicator_can_draw = 0;
    var _i = ds_grid_width(HiddenExitIndicator_dg) - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(HiddenExitIndicator_dg, _i, 2))
        {
            ds_grid_set(HiddenExitIndicator_dg, _i, 2, 0);
            var _x = ds_grid_get(HiddenExitIndicator_dg, _i, 3);
            var _y = ds_grid_get(HiddenExitIndicator_dg, _i, 4);
            draw_sprite_(HiddenExitIndicator_sprite, 0, _x, _y, -1, HiddenExitIndicator_xscale, HiddenExitIndicator_yscale);
        }
        _i--;
    }
}
if (TreasureMaps_can_draw)
{
    TreasureMaps_can_draw = 0;
    var _i = ds_grid_width(TreasureMaps_dg) - 1;
    while (_i >= 0)
    {
        if (ds_grid_get(TreasureMaps_dg, _i, 9))
        {
            ds_grid_set(TreasureMaps_dg, _i, 9, 0);
            var _x = ds_grid_get(TreasureMaps_dg, _i, 10);
            var _y = ds_grid_get(TreasureMaps_dg, _i, 11);
            var _spr = ds_grid_get(TreasureMaps_dg, _i, 12);
            var _pi = ds_grid_get(TreasureMaps_dg, _i, 13);
            pal_swap_set(global.palette_image, _pi);
            if (ds_grid_get(TreasureMaps_dg, _i, 8) == "_MAGIC")
            {
                draw_sprite_(TreasureMaps_Magic_sprite1, 0, _x, _y);
            }
            draw_sprite_(_spr, 0, _x, _y);
            pal_swap_reset();
        }
        _i--;
    }
}
if (BAIT_can_draw)
{
    BAIT_can_draw = 0;
    draw_sprite_(BAIT_SPRITE, 0, BAIT_draw_x, BAIT_draw_y, global.PI_MOB_ORG);
}
if (Encounters_can_draw)
{
    Encounters_can_draw = 0;
    if (_DEBUG_ENC)
    {
        _i = ds_grid_width(dg_enc_inst) - 1;
        while (_i >= 0)
        {
            if (!ds_grid_get(dg_enc_inst, _i, 0))
            {
            }
            else
            {
                var _x = PC_draw_x_base - (ENC_TRIG_HB_W >> 1);
                var _y = PC_draw_y_base - (ENC_TRIG_HB_H >> 1);
                draw_sprite_(525, 0, _x, _y, -1, ENC_TRIG_HB_W, ENC_TRIG_HB_H, 4235519);
                break;
            }
            _i--;
        }
    }
    var _i = ds_grid_width(dg_enc_inst) - 1;
    while (_i >= 0)
    {
        if (!ds_grid_get(dg_enc_inst, _i, 0))
        {
        }
        else
        {
            var _idx = bitNum(ds_grid_get(dg_enc_inst, _i, 0)) - 1;
            var _x = ds_grid_get(dg_enc_inst, _i, 1);
            var _y = ds_grid_get(dg_enc_inst, _i, 2);
            var _pi;
            if (_idx == FAIRY_IDX)
            {
                _pi = global.PI_MOB_ORG;
            }
            else
            {
                _pi = ENC_PI;
            }
            var _spr = ds_grid_get(dg_ENC_SPR, _idx, sign(g.counter1 & 8));
            draw_sprite_(_spr, 0, _x, _y, _pi);
            if (_DEBUG_ENC)
            {
                drawPointCross(_x, _y, 16776960, 16711935);
            }
        }
        _i--;
    }
}
if (PC_can_draw)
{
    PC_can_draw = 0;
    if (PC_draw_is_sheet)
    {
        PC_draw_is_sheet = 0;
        draw_sprite_part_(global.pc.Skin_image, 0, PC_draw_sheet_xl, PC_draw_sheet_yt, global.pc.Spritesheet_W, global.pc.Spritesheet_H, PC_draw_x, PC_draw_y, global.PI_PC1);
    }
    else
    {
        draw_sprite_(global.pc.Skin_image, PC_draw_image_idx, PC_draw_x, PC_draw_y, global.PI_PC1);
    }
}
if (Warp_can_draw)
{
    Warp_can_draw = 0;
    draw_sprite_(Warp_sprite, 0, Warp_draw_x, Warp_draw_y, Warp_pi, Warp_xscale, Warp_yscale);
}
if (WarpText_can_draw)
{
    WarpText_can_draw = 0;
    draw_text_(WarpText_draw_xl, WarpText_draw_yt, WarpText_text, WarpText_FONT, global.PI_GUI1);
}
if (_C1 && Pause_ALLOW_BUFFERING && g.overworld_paused)
{
    draw_text_(Pause_xl, Pause_yt, Pause_TEXT, Pause_FONT);
    exit;
}
if (ItemAcquiredIndicator_can_draw)
{
    ItemAcquiredIndicator_can_draw = 0;
    var _count1 = val(ds_map_find_value(f.dm_rando, "_Total_Location_Count"));
    for (var _i = 1; _i <= _count1; _i++)
    {
        var _datakey1 = "_Location" + hex_str(_i);
        if (val(ds_map_find_value(dm_rando_locations, _datakey1 + "_can_draw")))
        {
            ds_map_set(dm_rando_locations, _datakey1 + "_can_draw", 0);
            var _spr = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_Sprite"), 0);
            var _x = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_X"));
            var _y = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_Y"));
            draw_sprite_(_spr, 0, _x, _y - 1);
            var _text = ds_map_find_value(dm_rando_locations, _datakey1 + "_Text");
            if (!is_undefined(_text))
            {
                var _xl = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_Text" + "_XL"));
                var _yt = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_Text" + "_YT"));
                draw_text_(_xl, _yt, _text, ItemAcquiredIndicator_FONT);
            }
        }
    }
}
if (_C1 && g.DevTools_state)
{
    if (g.can_draw_Exit_hb || g.can_show_t_solid)
    {
        for (var _i = 0; _i < DRAW_ROWS; _i++)
        {
            for (var _j = 0; _j < DRAW_CLMS; _j++)
            {
                var _tid = ds_grid_get(dg_tid, _j, _i);
                if (!tile_exists(_tid))
                {
                    continue;
                }
                var _x = tile_get_x(_tid);
                var _y = tile_get_y(_tid);
                if (rectInView(_x, _y, T_SIZE, T_SIZE))
                {
                    var _ow_clm = (_ow_x + (_j << SHIFT)) >> SHIFT;
                    var _ow_row = (_ow_y + (_i << SHIFT)) >> SHIFT;
                    var _owrc = (_ow_row << 8) | _ow_clm;
                    _x += -_SIGN_X;
                    _y += -_SIGN_Y;
                    if (g.can_show_t_solid)
                    {
                        var _tsrc = ds_grid_get(dg_solid, _ow_clm, _ow_row);
                        if (_tsrc)
                        {
                            var _ts_x = ((_tsrc >> 0) & 15) << SHIFT;
                            var _ts_y = ((_tsrc >> 4) & 15) << SHIFT;
                            draw_background_part(TILESET_TILEMARKER, _ts_x, _ts_y, T_SIZE, T_SIZE, _x, _y);
                        }
                    }
                    if (g.can_draw_Exit_hb)
                    {
                        var _dk = hex_str(_owrc);
                        if (!is_undefined(ds_map_find_value(dm, _dk + "_RmName")))
                        {
                            var _tsrc;
                            if (ds_map_find_value(dm, _dk + "_Open"))
                            {
                                _tsrc = 160;
                            }
                            else
                            {
                                _tsrc = 180;
                            }
                            var _ts_x = ((_tsrc >> 0) & 15) << SHIFT;
                            var _ts_y = ((_tsrc >> 4) & 15) << SHIFT;
                            draw_background_part(TILESET_TILEMARKER, _ts_x, _ts_y, T_SIZE, T_SIZE, _x, _y);
                        }
                    }
                }
            }
        }
    }
}
