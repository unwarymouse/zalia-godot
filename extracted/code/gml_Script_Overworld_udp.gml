var _C1 = g.room_type == "C" && !exit_owrc;
draw_move_offset_x = 0;
draw_move_offset_y = 0;
Pause_xl = viewXC() - (Pause_TEXT_W >> 1);
Pause_yt = viewYC() - 4;
PC_can_draw = _C1 && (Warp_owrc != pcrc || !isVal(Warp_state, Warp_state_VANISH, Warp_state_OWRC_CHANGE, Warp_state_APPEAR));
PC_draw_image_idx = 96 | (pc_sprite_idx & 15);
PC_draw_xoff = PC_draw_XOFF;
PC_draw_yoff = PC_draw_YOFF;
PC_draw_x_base = ow_pc_xy(0);
PC_draw_y_base = ow_pc_xy(1);
PC_draw_x = PC_draw_x_base + PC_draw_xoff;
PC_draw_y = PC_draw_y_base + PC_draw_yoff;
var _idx = val(ds_map_find_value(global.pc.dm_skins, "_Current_Idx"));
PC_draw_is_sheet = val(ds_map_find_value(global.pc.dm_skins, hex_str(_idx) + "_source_is_file"));
PC_draw_sheet_xl = global.pc.Spritesheet_W * pc_sprite_idx;
PC_draw_sheet_yt = global.pc.Spritesheet_H * 14;
if (PC_draw_is_sheet)
{
    PC_draw_x -= (global.pc.Spritesheet_W >> 1);
    PC_draw_y -= (global.pc.Spritesheet_H >> 1);
}
Encounters_can_draw = _C1;
BAIT_can_draw = _C1 && BAIT_timer;
BAIT_draw_x = PC_draw_x_base + (BAIT_ow_x - pc_ow_x);
BAIT_draw_x += draw_move_offset_x;
BAIT_draw_y = PC_draw_y_base + (BAIT_ow_y - pc_ow_y);
BAIT_draw_y += draw_move_offset_y;
Warp_can_draw = 0;
Warp_sprite = 0;
Warp_xscale = 1;
Warp_yscale = 1;
WarpText_can_draw = 0;
if (_C1 && Warp_state)
{
    switch (Warp_state)
    {
        case Warp_state_FLUTE:
            if (flute_timer & 1)
            {
                Warp_sprite = 623;
                Warp_xscale = sign_(flute_timer & 16);
            }
            break;
        case Warp_state_SPIN_UP:
            Warp_sprite = 623;
            if (Warp_timer < 8)
            {
                Warp_xscale = sign_(Warp_timer & 1);
            }
            else if (Warp_timer < 20)
            {
                Warp_xscale = sign_(Warp_timer & 2);
            }
            else if (Warp_timer < 40)
            {
                Warp_xscale = sign_(Warp_timer & 4);
            }
            else
            {
                Warp_xscale = sign_(Warp_timer & 8);
            }
            break;
        case Warp_state_SPIN_DOWN:
            if (Warp_timer > 24 || Warp_timer & 1)
            {
                Warp_sprite = 623;
            }
            if (Warp_timer > (Warp_DURATION1 - 12))
            {
                Warp_xscale = sign_(Warp_timer & 1);
            }
            else if (Warp_timer > (Warp_DURATION1 - 36))
            {
                Warp_xscale = sign_(Warp_timer & 2);
            }
            else if (Warp_timer > (Warp_DURATION1 - 64))
            {
                Warp_xscale = sign_(Warp_timer & 4);
            }
            else
            {
                Warp_xscale = sign_(Warp_timer & 8);
            }
            break;
    }
    if (Warp_sprite || (Warp_state == Warp_state_VANISH && Warp_timer > (Warp_DURATION3 - 16)) || (Warp_state == Warp_state_APPEAR && Warp_timer < 16))
    {
        Warp_can_draw = 1;
        Warp_draw_x = ((Warp_owrc >> 0) & 255) << SHIFT;
        Warp_draw_x += (T_SIZE >> 1);
        Warp_draw_x = PC_draw_x_base + (Warp_draw_x - pc_ow_x);
        Warp_draw_x += draw_move_offset_x;
        Warp_draw_y = ((Warp_owrc >> 8) & 255) << SHIFT;
        Warp_draw_y += (T_SIZE >> 1);
        Warp_draw_y = PC_draw_y_base + (Warp_draw_y - pc_ow_y);
        Warp_draw_y += draw_move_offset_y;
        if (Warp_sprite)
        {
            Warp_pi = ds_grid_get(p.dg_PI_SEQ, 0, (Warp_timer >> 2) & 3) + p.PI_LIT1;
            if (Warp_state == Warp_state_FLUTE || Warp_state == Warp_state_SPIN_UP)
            {
                WarpText_can_draw = 1;
                WarpText_text = ds_grid_get(Warp_dg_DESTINATIONS, Warp_destination_num - 1, 2);
                WarpText_draw_xl = Warp_draw_x;
                WarpText_draw_xl -= ((WarpText_FONT_W * string_length(WarpText_text)) >> 1);
                WarpText_draw_yt = Warp_draw_y;
                WarpText_draw_yt -= (10 + WarpText_FONT_W);
            }
        }
        else
        {
            var _val = (Warp_timer - Warp_state) == Warp_state_VANISH;
            _val &= 15;
            if (_val > 10)
            {
                Warp_sprite = 620;
            }
            else if (_val > 6)
            {
                Warp_sprite = 621;
            }
            else
            {
                Warp_sprite = 622;
            }
            Warp_pi = global.PI_GUI1;
        }
    }
}
TreasureMaps_can_draw = 0;
if (_C1 && f.items & 25165824)
{
    if (g.counter1 & 16)
    {
        TreasureMaps_Kakusu_sprite = 121;
    }
    else
    {
        TreasureMaps_Kakusu_sprite = 123;
    }
    var _val = 40;
    if ((g.counter0 & _val) == _val)
    {
        TreasureMaps_Heart_sprite = 480;
    }
    else
    {
        TreasureMaps_Heart_sprite = 481;
    }
    TreasureMaps_Magic_sprite0 = 501;
    switch (get_bottle_bubbling_frame())
    {
        case 0:
            TreasureMaps_Magic_sprite1 = 502;
            break;
        case 1:
            TreasureMaps_Magic_sprite1 = 503;
            break;
        case 2:
            TreasureMaps_Magic_sprite1 = 504;
            break;
    }
    if (g.counter1 & 16)
    {
        TreasureMaps_1up_sprite = 465;
    }
    else
    {
        TreasureMaps_1up_sprite = 466;
    }
    TreasureMaps_Key_sprite = val(ds_map_find_value(g.dm_ITEM, "_KEY_Sprite"), 0);
    _i = ds_grid_width(TreasureMaps_dg) - 1;
    while (_i >= 0)
    {
        var _x = PC_draw_x_base;
        _x += (ds_grid_get(TreasureMaps_dg, _i, 2) - pc_ow_x);
        _x += draw_move_offset_x;
        var _y = PC_draw_y_base;
        _y += (ds_grid_get(TreasureMaps_dg, _i, 3) - pc_ow_y);
        _y += draw_move_offset_y;
        ds_grid_set(TreasureMaps_dg, _i, 9, rectInView((_x >> SHIFT) << SHIFT, (_y >> SHIFT) << SHIFT, T_SIZE, T_SIZE));
        if (ds_grid_get(TreasureMaps_dg, _i, 9))
        {
            TreasureMaps_can_draw = 1;
            var _yoff, _spr, _pi;
            switch (ds_grid_get(TreasureMaps_dg, _i, 8))
            {
                default:
                    _spr = 0;
                    _pi = global.PI_MOB_ORG;
                    _yoff = 0;
                    break;
                case "_Kakusu":
                    _spr = TreasureMaps_Kakusu_sprite;
                    _pi = TreasureMaps_Kakusu_PI;
                    _yoff = TreasureMaps_Kakusu_YOFF;
                    break;
                case "_HEART":
                    _spr = TreasureMaps_Heart_sprite;
                    _pi = TreasureMaps_Heart_PI;
                    _yoff = TreasureMaps_Heart_YOFF;
                    break;
                case "_MAGIC":
                    _spr = TreasureMaps_Magic_sprite0;
                    _pi = TreasureMaps_Magic_PI;
                    _yoff = TreasureMaps_Magic_YOFF;
                    break;
                case "_1UP":
                    _spr = TreasureMaps_1up_sprite;
                    _pi = TreasureMaps_1up_PI;
                    _yoff = TreasureMaps_1up_YOFF;
                    break;
                case "_KEY":
                    _spr = TreasureMaps_Key_sprite;
                    _pi = TreasureMaps_Key_PI;
                    _yoff = TreasureMaps_Key_YOFF;
                    break;
            }
            ds_grid_set(TreasureMaps_dg, _i, 10, _x);
            ds_grid_set(TreasureMaps_dg, _i, 11, _y + _yoff);
            ds_grid_set(TreasureMaps_dg, _i, 12, _spr);
            ds_grid_set(TreasureMaps_dg, _i, 13, _pi);
        }
        _i--;
    }
}
BootsTileIndicator_can_draw = g.room_type == "C" && f.items & 8;
HiddenExitIndicator_can_draw = 0;
HiddenExitIndicator_sprite = 0;
HiddenExitIndicator_xscale = 1;
HiddenExitIndicator_yscale = 1;
if (_C1 && g.HiddenExitIndicator_enabled)
{
    HiddenExitIndicator_counter = (HiddenExitIndicator_counter + 1) & 255;
    if (HiddenExitIndicator_counter & 32)
    {
        if (!(HiddenExitIndicator_counter & 31))
        {
            HiddenExitIndicator_xoff = choose(0, 1, -1);
            HiddenExitIndicator_yoff = choose(0, 1, -1);
        }
        var _val = HiddenExitIndicator_counter & 31;
        if (_val < 24 || !(_val & 1))
        {
            _i = ds_grid_width(HiddenExitIndicator_dg) - 1;
            while (_i >= 0)
            {
                var _clm = ds_grid_get(HiddenExitIndicator_dg, _i, 0);
                var _row = ds_grid_get(HiddenExitIndicator_dg, _i, 1);
                var _x = ow_pc_xy(0) + ((_clm << 4) - pc_ow_x);
                _x += draw_move_offset_x;
                _x += 8;
                var _y = ow_pc_xy(1) + ((_row << 4) - pc_ow_y);
                _y += draw_move_offset_y;
                _y += 8;
                if (rectInView((_x >> 4) << 4, (_y >> 4) << 4, T_SIZE, T_SIZE))
                {
                    HiddenExitIndicator_can_draw = 1;
                    ds_grid_set(HiddenExitIndicator_dg, _i, 2, 1);
                    ds_grid_set(HiddenExitIndicator_dg, _i, 3, _x + HiddenExitIndicator_xoff);
                    ds_grid_set(HiddenExitIndicator_dg, _i, 4, _y + HiddenExitIndicator_yoff);
                }
                _i--;
            }
            if (HiddenExitIndicator_can_draw)
            {
                if (_val < 8)
                {
                    HiddenExitIndicator_sprite = 620;
                }
                else if (_val < 16)
                {
                    HiddenExitIndicator_sprite = 621;
                }
                else
                {
                    HiddenExitIndicator_sprite = 622;
                }
                if (_val >= 16)
                {
                    if (_val & 4)
                    {
                        HiddenExitIndicator_xscale = -1;
                    }
                    if (_val & 8)
                    {
                        HiddenExitIndicator_yscale = -1;
                    }
                }
            }
        }
    }
    else if (!(HiddenExitIndicator_counter & 31) && !irandom(1))
    {
        HiddenExitIndicator_counter = (HiddenExitIndicator_counter + 16) & 255;
    }
}
ItemAcquiredIndicator_can_draw = 0;
if (_C1 && global.MarkItemLocations_state && g.counter1 & 64)
{
    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_PBAG_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations")))
    {
        var _count = val(ds_map_find_value(f.dm_rando, "_Total_Location_Count"));
        for (_i = 1; _i <= _count; _i++)
        {
            var _datakey1 = "_Location" + hex_str(_i);
            _owrc = val(ds_map_find_value(dm_rando_locations, _datakey1 + "_OWRC"), -1);
            if (_owrc != -1)
            {
                if (global.MarkItemLocations_state == 2 || val(ds_map_find_value(dm_rando_locations, _datakey1 + "_Acquired")))
                {
                    var _item_id = ds_map_find_value(f.dm_rando, _datakey1 + "_Item" + "_ID" + "_Randomized");
                    if (!is_undefined(_item_id))
                    {
                        var _x = ow_pc_xy(0);
                        _x += ((byte(_owrc >> 0) << SHIFT) - pc_ow_x);
                        _x += draw_move_offset_x;
                        _x += 8;
                        ds_map_set(dm_rando_locations, _datakey1 + "_X", _x);
                        var _y = ow_pc_xy(1);
                        _y += ((byte(_owrc >> 8) << SHIFT) - pc_ow_y);
                        _y += draw_move_offset_y;
                        _y += 8;
                        ds_map_set(dm_rando_locations, _datakey1 + "_Y", _y);
                        if (rectInView((_x >> SHIFT) << SHIFT, (_y >> SHIFT) << SHIFT, T_SIZE, T_SIZE))
                        {
                            ItemAcquiredIndicator_can_draw = 1;
                            ds_map_set(dm_rando_locations, _datakey1 + "_can_draw", 1);
                            var _owrc_ = hex_str(_owrc);
                            var _count1 = val(ds_map_find_value(dm_rando_locations, _owrc_ + "_Item" + "_Count"));
                            var _count2 = val(ds_map_find_value(dm_rando_locations, _owrc_ + "_Acquired" + "_Count"));
                            var _spr;
                            if (val(ds_map_find_value(dm_rando_locations, _owrc_ + "_Varied")))
                            {
                                if (_count2 < _count1)
                                {
                                    _spr = 706;
                                }
                                else
                                {
                                    _spr = 710;
                                }
                            }
                            else if (string_pos("_PBAG", _item_id))
                            {
                                if (_count2 < _count1)
                                {
                                    _spr = 706;
                                }
                                else
                                {
                                    _spr = 709;
                                }
                            }
                            else if (string_pos("_KEY", _item_id))
                            {
                                if (_count2 < _count1)
                                {
                                    _spr = 706;
                                }
                                else
                                {
                                    _spr = 708;
                                }
                            }
                            else if (_count2 < _count1)
                            {
                                _spr = 706;
                            }
                            else
                            {
                                _spr = 707;
                            }
                            ds_map_set(dm_rando_locations, _datakey1 + "_Sprite", _spr);
                            if (global.MarkItemLocations_state == 2 || (_count1 > 1 && _count2))
                            {
                                _text = string(_count2) + "/" + string(_count1);
                                _x -= ((string_length(_text) * ItemAcquiredIndicator_FONT_W) >> 1);
                                _y += 5;
                                ds_map_set(dm_rando_locations, _datakey1 + "_Text", _text);
                                ds_map_set(dm_rando_locations, _datakey1 + "_Text" + "_XL", _x);
                                ds_map_set(dm_rando_locations, _datakey1 + "_Text" + "_YT", _y);
                            }
                        }
                    }
                }
            }
        }
    }
}
