var _C1 = !dest_dist && !exit_owrc && !flute_timer;
RandoTSRC_active = global.can_rando_ow_tsrc && ds_map_size(dm_Rando_TSRC);
move_x = 0;
move_y = 0;
if (_C1)
{
    if (Input.heldHV & 1)
    {
        pc_dir = 1;
    }
    else if (Input.heldHV & 2)
    {
        pc_dir = 2;
    }
    else if (Input.heldHV & 4)
    {
        pc_dir = 4;
    }
    else if (Input.heldHV & 8)
    {
        pc_dir = 8;
    }
}
var _PC_DIR_SIGN_X = bit_dir(pc_dir & 3);
var _PC_DIR_SIGN_Y = bit_dir(pc_dir & 12);
var _val = ds_grid_get(dg_area, (pcrc >> 0) & 255, (pcrc >> 8) & 255);
if (_val + 1 && (_val & 255) < ds_list_size(g.dl_AREA_NAME))
{
    g.area_name = ds_list_find_value(g.dl_AREA_NAME, _val & 255);
}
if (_C1 && !Warp_is_warping && Input.heldHV)
{
    var _pc_clm = ((pcrc >> 0) & 255) + _PC_DIR_SIGN_X;
    var _pc_row = ((pcrc >> 8) & 255) + _PC_DIR_SIGN_Y;
    var _ow_clm = _pc_clm + (_PC_DIR_SIGN_X * OW_CLMS_PAD);
    var _ow_row = _pc_row + (_PC_DIR_SIGN_Y * OW_ROWS_PAD);
    if (is_in_grid(_ow_clm, _ow_row, OW_CLMS, OW_ROWS))
    {
        _val = ds_grid_get(dg_solid, _pc_clm, _pc_row);
        if (!_val || !isVal(_val, 1, 2))
        {
            if (f.items & 8 || !isVal(_val, 17, 18))
            {
                dest_dist = T_SIZE;
                mot = MOT_WALK;
                move_distance = 0;
                var _tsrc = ds_grid_get(dg_tsrc, _pc_clm, _pc_row);
                var _tsrc1 = _tsrc & 255;
                if (_tsrc1 == 56 || _tsrc1 == 57 || _tsrc1 == 58 || _tsrc1 == 59)
                {
                    move_spd = MOVE_SPD_2;
                    move_speed = move_SPEED2;
                    if (RandoTSRC_active)
                    {
                        move_spd = MOVE_SPD_1;
                        move_speed = move_SPEED1;
                    }
                }
                else
                {
                    move_spd = MOVE_SPD_1;
                    move_speed = move_SPEED1;
                }
            }
        }
    }
}
if (!dest_dist && Input.pressedC)
{
    if (Input.Jump_pressed)
    {
        if (f.items & 64 && _C1)
        {
            var _pc_clm = (pcrc >> 0) & 255;
            var _pc_row = (pcrc >> 8) & 255;
            var _ow_clm = (_pc_clm + _PC_DIR_SIGN_X) & 255;
            var _ow_row = (_pc_row + _PC_DIR_SIGN_Y) & 255;
            var _owrc = (_ow_row << 8) | _ow_clm;
            var _rm_clm = (DRAW_CLMS >> 1) + _PC_DIR_SIGN_X;
            var _rm_row = (DRAW_ROWS >> 1) + _PC_DIR_SIGN_Y;
            var _tsrc = ds_grid_get(dg_tsrc, _ow_clm, _ow_row);
            var _tsrc1 = _tsrc & 255;
            if (RandoTSRC_active)
            {
                var _val1 = ds_map_find_value(dm_Rando_TSRC, hex_str(_tsrc));
                if (!is_undefined(_val1))
                {
                    _tsrc = (_val1 >> 2) << 2;
                }
            }
            if (_owrc == val(ds_map_find_value(dm, "_OWRC_New_Kasuto01")))
            {
                if (!val(ds_map_find_value(dm, hex_str(_owrc) + "_Open")))
                {
                    ds_map_set(dm, hex_str(_owrc) + "_Open", 1);
                    _tsrc = (TILESET1_TS_IDX << 8) | 114;
                    Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                    aud_play_sound(get_audio_theme_track("_BlockBreak"));
                    aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
                    if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
                    {
                        Overworld_tile_change_3(anarkhya_TSRC_NEWKAS, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH1, 0);
                        ds_grid_set(dg_anarkhya_tsrc, _ow_clm, _ow_row, anarkhya_TSRC_NEWKAS);
                    }
                }
            }
            else if (!is_undefined(ds_map_find_value(dm, "_Forest_Hammer" + hex_str(_owrc))))
            {
                var _datakey = "_Forest_Hammer";
                var _data = ds_map_find_value(dm, _datakey + hex_str(_owrc));
                _data = strR(_data, string_length(_datakey) + 2);
                _data = str_hex(_data);
                switch (_data)
                {
                    default:
                        _tsrc = (TILESET1_TS_IDX << 8) | 32;
                        Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                        aud_play_sound(get_audio_theme_track("_BlockBreak"));
                        break;
                    case 257:
                        if (!val(ds_map_find_value(dm, hex_str(_owrc) + "_Open")))
                        {
                            ds_map_set(dm, hex_str(_owrc) + "_Open", 1);
                            _tsrc = (TILESET1_TS_IDX << 8) | 239;
                            aud_play_sound(get_audio_theme_track("_Secret"));
                            Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                            aud_play_sound(get_audio_theme_track("_BlockBreak"));
                        }
                        break;
                }
            }
            else if (_tsrc1 == 48)
            {
                _tsrc = (TILESET1_TS_IDX << 8) | 32;
                Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
            }
            else if (inRange(_tsrc1, 96, 103))
            {
                _tsrc = val(ds_map_find_value(dm, hex_str(_owrc) + "_TSRC" + "_Under" + "_Boulder"), (TILESET1_TS_IDX << 8) | 213);
                Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
                if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
                {
                    if (ds_list_find_index(dl_BoulderCircle_OWRC, _owrc) == -1)
                    {
                        Overworld_tile_change_3(anarkhya_TSRC_RUBBLE, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH2, 0);
                        ds_grid_set(dg_anarkhya_tsrc_detail, _ow_clm, _ow_row, anarkhya_TSRC_RUBBLE);
                    }
                    else
                    {
                        Overworld_tile_change_3(0, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH2, -1);
                        ds_grid_set(dg_anarkhya_tsrc_detail, _ow_clm, _ow_row, 0);
                    }
                }
                var _datakey = "_Boulder_Circle";
                if (!val(ds_map_find_value(f.dm_quests, _datakey + "_Complete")))
                {
                    var _idx = ds_list_find_index(dl_BoulderCircle_OWRC, _owrc);
                    if (_idx + 1)
                    {
                        ds_list_add(dl_BoulderCircle_broke_order, _idx + 1);
                        var _count = ds_list_size(dl_BoulderCircle_broke_order);
                        if (_count == 8)
                        {
                            var _complete = 1;
                            for (var _i = 0; _i < _count; _i++)
                            {
                                _val = ds_map_find_value(f.dm_quests, _datakey + "_Order" + hex_str(_i + 1));
                                if (is_undefined(_val) || _val != ds_list_find_value(dl_BoulderCircle_broke_order, _i))
                                {
                                    _complete = 0;
                                    break;
                                }
                            }
                            if (_complete)
                            {
                                ds_map_set(f.dm_quests, _datakey + "_Complete", 1);
                                _owrc = BoulderCircle_center_OWRC;
                                _ow_clm = (_owrc >> 0) & 255;
                                _ow_row = (_owrc >> 8) & 255;
                                _pc_clm = (pcrc >> 0) & 255;
                                _pc_row = (pcrc >> 8) & 255;
                                _rm_clm = (DRAW_CLMS >> 1) + (_ow_clm - _pc_clm);
                                _rm_row = (DRAW_ROWS >> 1) + (_ow_row - _pc_row);
                                _tsrc = BoulderCircle_center_TSRC;
                                Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                                aud_play_sound(get_audio_theme_track("_Secret"));
                                if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
                                {
                                    Overworld_tile_change_3(anarkhya_TSRC_HOLE, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH1, 0);
                                    ds_grid_set(dg_anarkhya_tsrc, _ow_clm, _ow_row, anarkhya_TSRC_HOLE);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    else if (Input.Attack_pressed)
    {
        if (f.items & 16)
        {
            var _warp_qualified = 0;
            if (g.Rando_FLUTE_WARPING && Input.Magic_held && val(ds_map_find_value(f.dm_quests, "_Warp_Qualified")))
            {
                if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Dungeon_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Town_Locations")))
                {
                    _warp_qualified = 1;
                }
            }
            if (_warp_qualified)
            {
                if (!exit_owrc)
                {
                    if (!Warp_state || Warp_state == Warp_state_FLUTE || Warp_state == Warp_state_SPIN_UP)
                    {
                        if (!Warp_state)
                        {
                            var _INST = aud_play_sound(get_audio_theme_track(Warp_FLUTE_THEME));
                            flute_timer = round(audio_sound_length(_INST) * room_speed) + 8;
                            Warp_timer = flute_timer;
                            Warp_owrc = pcrc;
                            Warp_state = Warp_state_FLUTE;
                        }
                        var _count = ds_grid_width(Warp_dg_DESTINATIONS);
                        for (var _i = 0; _i < _count; _i++)
                        {
                            Warp_destination_num++;
                            if (Warp_destination_num > _count)
                            {
                                Warp_destination_num = 1;
                            }
                            _val = ds_grid_get(Warp_dg_DESTINATIONS, Warp_destination_num - 1, 0);
                            if (val(ds_map_find_value(f.dm_quests, "_Warp_Qualified" + _val)))
                            {
                                break;
                            }
                        }
                    }
                }
            }
            else if (_C1 && !Warp_is_warping)
            {
                var _INST = aud_play_sound(get_audio_theme_track("_Flute"));
                flute_timer = round(audio_sound_length(_INST) * room_speed) + 8;
            }
        }
    }
}
if (!flute_timer)
{
    pc_sprite_idx = bitNum(pc_dir) - 1;
    pc_sprite_idx += (4 * (mot == MOT_RAFT));
    pc_sprite_idx = pc_sprite_idx << 1;
    pc_sprite_idx += (dest_dist && dest_dist < (T_SIZE >> 1));
    if (mot == MOT_RAFT)
    {
        if (pc_dir & 3)
        {
            pc_x_scale = _PC_DIR_SIGN_X;
        }
        else
        {
            pc_x_scale = 1;
        }
    }
    else
    {
        pc_x_scale = 1;
    }
}
if (dest_dist)
{
    move_distance += move_speed;
}
var _IS_MOVE_FRAME;
if (move_SYS == 2)
{
    _IS_MOVE_FRAME = dest_dist && move_distance >= 1;
}
else
{
    _IS_MOVE_FRAME = dest_dist && !(g.counter1 & (move_spd - 1));
}
move_distance = frac(move_distance);
if (dest_dist)
{
    exit_owrc = 0;
}
if (_IS_MOVE_FRAME)
{
    dest_dist--;
    move_x = -_PC_DIR_SIGN_X;
    move_y = -_PC_DIR_SIGN_Y;
    if (!(dest_dist & (T_SIZE - 1)))
    {
        var _pc_clm = (pcrc >> 0) & 255;
        var _pc_row = (pcrc >> 8) & 255;
        _pc_clm += -move_x;
        _pc_row += -move_y;
        pcrc = (_pc_row << 8) | _pc_clm;
        pcrc_map = pcrc;
        if (f.items & 8 && !dest_dist)
        {
            WaterSparkle_refresh(pcrc);
        }
    }
}
Overworld_enc_spawn_update();
Overworld_enc_inst_update();
if (_IS_MOVE_FRAME)
{
    if (mot == MOT_WALK)
    {
        pc_step_counter = (pc_step_counter + 1) & 255;
    }
    if (!dest_dist)
    {
        mot = 0;
        move_speed = 0;
        move_distance = 0;
        var _PCRC_ = hex_str(pcrc);
        _val = val(ds_map_find_value(dm, _PCRC_ + "_Raft"));
        if (_val && f.items & 4)
        {
            var _rc1 = pcrc;
            var _rc2 = val(ds_map_find_value(dm, "_Raft" + hex_str(_val ^ 3) + "_OWRC"));
            if (_rc2)
            {
                _val = abs(_rc2 - _rc1);
                var _dir = (1 + (_rc1 > _rc2)) << ((_val > 255) << 1);
                if ((_dir & 3 && pc_dir != (_dir ^ 3)) || (_dir & 12 && pc_dir != (_dir ^ 12)))
                {
                    mot = MOT_RAFT;
                    pc_dir = _dir;
                    var _SHIFT = (_val > 255) << 3;
                    dest_dist = _val >> _SHIFT;
                    dest_dist = dest_dist << SHIFT;
                    move_spd = MOVE_SPD_1;
                    move_speed = move_SPEED1;
                    move_distance = 0;
                    aud_play_sound(get_audio_theme_track("_Fairy_Greeting"));
                }
            }
        }
        else if (!is_undefined(ds_map_find_value(dm, _PCRC_ + "_RmName")))
        {
            if (val(ds_map_find_value(dm, _PCRC_ + "_Open")))
            {
                var _datakey = _PCRC_ + hex_str(pc_dir) + "_Exit";
                if (!is_undefined(ds_map_find_value(dm, _datakey)))
                {
                    exit_owrc = pcrc;
                }
            }
        }
    }
}
if (flute_timer)
{
    flute_timer--;
    if (!flute_timer && Warp_state != Warp_state_FLUTE)
    {
        var _pc_clm = (pcrc >> 0) & 255;
        var _pc_row = (pcrc >> 8) & 255;
        var _ow_clm = _pc_clm + _PC_DIR_SIGN_X;
        var _ow_row = _pc_row + _PC_DIR_SIGN_Y;
        var _owrc = (_ow_row << 8) | _ow_clm;
        var _tsrc = ds_grid_get(dg_tsrc, _ow_clm, _ow_row);
        if (val(ds_map_find_value(dm, hex_str(_owrc) + "_River_Devil" + "_State")))
        {
            ds_map_set(dm, hex_str(_owrc) + "_River_Devil" + "_State", 0);
            aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
            var _rm_clm = (DRAW_CLMS >> 1) + _PC_DIR_SIGN_X;
            var _rm_row = (DRAW_ROWS >> 1) + _PC_DIR_SIGN_Y;
            _tsrc = val(ds_map_find_value(dm, hex_str(_owrc) + "_TSRC" + "_Under" + "_River_Devil"), -1);
            if (_tsrc == -1)
            {
                switch (val(ds_map_find_value(dm, hex_str(_owrc) + "_River_Devil")))
                {
                    default:
                        _tsrc = (TILESET1_TS_IDX << 8) | 212;
                        break;
                    case 1:
                        _tsrc = (TILESET1_TS_IDX << 8) | 179;
                        break;
                }
            }
            Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
            if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
            {
                Overworld_tile_change_3(0, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH2, -1);
                ds_grid_set(dg_anarkhya_tsrc_detail, _ow_clm, _ow_row, 0);
            }
        }
        else
        {
            _ow_clm = _pc_clm;
            _ow_row = _pc_row + 2;
            _owrc = (_ow_row << 8) | _ow_clm;
            if (_owrc == val(ds_map_find_value(dm, "_OWRC_Three_Eye_Rock_Palace01")) && !val(ds_map_find_value(dm, hex_str(_owrc) + "_Open")))
            {
                aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
                ds_map_set(dm, hex_str(_owrc) + "_Open", 1);
                var _rm_clm = DRAW_CLMS >> 1;
                var _rm_row = (DRAW_ROWS >> 1) + 2;
                _tsrc = (TILESET1_TS_IDX << 8) | 145;
                Overworld_tile_change_1a(_rm_clm, _rm_row, _ow_clm, _ow_row, _tsrc);
                if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
                {
                    Overworld_tile_change_3(anarkhya_TSRC_PALACE, _rm_clm << SHIFT, _rm_row << SHIFT, anarkhya_TILE_DEPTH2, 0);
                    ds_grid_set(dg_anarkhya_tsrc_detail, _ow_clm, _ow_row, anarkhya_TSRC_PALACE);
                }
            }
        }
    }
}
if (Warp_timer)
{
    Warp_timer--;
}
switch (Warp_state)
{
    case Warp_state_FLUTE:
        if (Warp_timer)
        {
            break;
        }
        Warp_timer = Warp_DURATION2;
        Warp_state = Warp_state_SPIN_UP;
        break;
    case Warp_state_SPIN_UP:
        if (Warp_timer)
        {
            break;
        }
        if (pcrc == Warp_owrc && !exit_owrc)
        {
            Warp_is_warping = 1;
        }
        Warp_timer = Warp_DURATION3;
        Warp_state = Warp_state_VANISH;
        break;
    case Warp_state_VANISH:
        if (Warp_timer)
        {
            break;
        }
        if (Warp_is_warping && !exit_owrc)
        {
            Warp_timer = 32;
            Warp_state = Warp_state_OWRC_CHANGE;
        }
        else
        {
            Warp_owrc = 0;
            Warp_destination_num = 0;
            Warp_is_warping = 0;
            Warp_timer = 0;
            Warp_state = 0;
        }
        break;
    case Warp_state_OWRC_CHANGE:
        g.surf.draw_clear_color = p.C_BLK1;
        if (Warp_timer)
        {
            break;
        }
        var _idx = clamp(Warp_destination_num - 1, 0, ds_grid_width(Warp_dg_DESTINATIONS) - 1);
        pcrc = ds_grid_get(Warp_dg_DESTINATIONS, _idx, 1);
        var _OW_X = ((pcrc >> 0) & 255) << SHIFT;
        var _OW_Y = ((pcrc >> 8) & 255) << SHIFT;
        _OW_X += (T_SIZE >> 1);
        _OW_Y += (T_SIZE >> 1);
        _OW_X -= DRAW_W_;
        _OW_Y -= DRAW_H_;
        Overworld_refresh_tiles(_OW_X, _OW_Y);
        BAIT_timer = 0;
        BAIT_owrc = 0;
        BAIT_ow_x = 0;
        BAIT_ow_y = 0;
        enc_spawn_timer = 8;
        enc_spawn_timer += enc_spawn_timer_add;
        enc_spawn_timer_add = 0;
        ds_grid_clear(dg_enc_inst, 0);
        Warp_owrc = pcrc;
        Warp_timer = Warp_DURATION3;
        Warp_state = Warp_state_APPEAR;
        break;
    case Warp_state_APPEAR:
        if (Warp_timer)
        {
            break;
        }
        Warp_timer = Warp_DURATION1;
        Warp_state = Warp_state_SPIN_DOWN;
        break;
    case Warp_state_SPIN_DOWN:
        if (Warp_timer)
        {
            break;
        }
        Warp_owrc = 0;
        Warp_destination_num = 0;
        Warp_is_warping = 0;
        Warp_timer = 0;
        Warp_state = 0;
        break;
}
if (!flute_timer)
{
    if (WaterSparkle_timer)
    {
        WaterSparkle_timer--;
        if (!WaterSparkle_timer)
        {
            WaterSparkle_timer = WaterSparkle_DURATION0;
            WaterSparkle_refresh(pcrc);
        }
    }
}
if (f.items & 8)
{
    var _clm = (pcrc >> 0) & 255;
    var _row = (pcrc >> 8) & 255;
    var _dl_OWRC = ds_list_create();
    var _owrc = pcrc;
    if (ds_list_find_index(dl_BTI_OWRC, _owrc) != -1)
    {
        ds_list_add(_dl_OWRC, _owrc);
    }
    if ((_clm + 1) < OW_CLMS)
    {
        _owrc = (_row << 8) | (_clm + 1);
        if (ds_list_find_index(dl_BTI_OWRC, _owrc) != -1)
        {
            ds_list_add(_dl_OWRC, _owrc);
        }
    }
    if ((_clm - 1) >= 0)
    {
        _owrc = (_row << 8) | (_clm - 1);
        if (ds_list_find_index(dl_BTI_OWRC, _owrc) != -1)
        {
            ds_list_add(_dl_OWRC, _owrc);
        }
    }
    if ((_row + 1) < OW_ROWS)
    {
        _owrc = ((_row + 1) << 8) | _clm;
        if (ds_list_find_index(dl_BTI_OWRC, _owrc) != -1)
        {
            ds_list_add(_dl_OWRC, _owrc);
        }
    }
    if ((_row - 1) >= 0)
    {
        _owrc = ((_row - 1) << 8) | _clm;
        if (ds_list_find_index(dl_BTI_OWRC, _owrc) != -1)
        {
            ds_list_add(_dl_OWRC, _owrc);
        }
    }
    ds_list_clear(dl_WaterSparkle_idx);
    var _i = ds_grid_width(dg_BTI) - 1;
    while (_i >= 0)
    {
        _owrc = ds_grid_get(dg_BTI, _i, 0);
        if (ds_list_find_index(_dl_OWRC, _owrc) != -1)
        {
            ds_grid_set_post(dg_BTI, _i, 1, ds_grid_get(dg_BTI, _i, 1) + 1);
            _val = ds_grid_get(dg_BTI, _i, 1) - BTI_DURATION2;
            if (_val)
            {
                ds_grid_set(dg_BTI, _i, 1, BTI_DURATION2);
                ds_grid_set(dg_BTI, _i, 1, ds_grid_get(dg_BTI, _i, 1) + (_val % BTI_DURATION4));
            }
        }
        else if (ds_grid_get(dg_BTI, _i, 1))
        {
            ds_grid_set_post(dg_BTI, _i, 1, ds_grid_get(dg_BTI, _i, 1) - 1);
            if (ds_grid_get(dg_BTI, _i, 1) < BTI_DURATION2)
            {
                ds_grid_set(dg_BTI, _i, 1, 0);
            }
        }
        var _val1 = ds_grid_get(dg_BTI, _i, 1) - BTI_DURATION2;
        if (_val1 >= 0)
        {
            ds_list_add(dl_WaterSparkle_idx, _i);
            for (_j = 0; _j < 3; _j++)
            {
                var _idx = 2 + (_j << 1);
                var _val2 = BTI_DURATION0 * _j;
                _val = (global.App_frame_count - _val2) % BTI_DURATION3;
                if (!_val)
                {
                    ds_grid_set(dg_BTI, _i, _idx + 1, WaterSparkle_get_new_rc());
                }
                ds_grid_set(dg_BTI, _i, _idx, 0);
                _val2 = (BTI_DURATION3 + BTI_DURATION0) * _j;
                if (_val1 >= _val2)
                {
                    if (_val >= BTI_DURATION1)
                    {
                        ds_grid_set(dg_BTI, _i, _idx, 0);
                    }
                    else if (_val >= (BTI_DURATION1 - (BTI_DURATION1 >> 2)))
                    {
                        ds_grid_set(dg_BTI, _i, _idx, 2);
                    }
                    else
                    {
                        ds_grid_set(dg_BTI, _i, _idx, 1);
                    }
                }
            }
        }
        _i--;
    }
    ds_list_destroy(_dl_OWRC);
    _dl_OWRC = undefined;
}
pc_ow_x = ((pcrc >> 0) & 255) << SHIFT;
pc_ow_y = ((pcrc >> 8) & 255) << SHIFT;
pc_ow_x += (T_SIZE >> 1);
pc_ow_y += (T_SIZE >> 1);
_val = dest_dist & (T_SIZE - 1);
if (_val)
{
    _val = T_SIZE - _val;
    pc_ow_x += (_val * _PC_DIR_SIGN_X);
    pc_ow_y += (_val * _PC_DIR_SIGN_Y);
}
if (exit_owrc)
{
    g.overworld_paused = 0;
    audio_stop_sound(global.OVERWORLD.Pause_SOUND1);
    audio_stop_sound(global.OVERWORLD.Pause_SOUND2);
}
switch ((g.counter0 & 127) >> 5)
{
    case 0:
        background_assign(ts_OverworldAnim01, ts_OverworldAnim01_00);
        break;
    case 1:
        background_assign(ts_OverworldAnim01, ts_OverworldAnim01_01);
        break;
    case 2:
        background_assign(ts_OverworldAnim01, ts_OverworldAnim01_02);
        break;
    case 3:
        background_assign(ts_OverworldAnim01, ts_OverworldAnim01_03);
        break;
}
if (g.room_type == "C" && !exit_owrc && !g.overworld_paused && (move_x != 0 || move_y != 0))
{
    var _OFF = T_SIZE - 1;
    var _pc_clm = (pcrc >> 0) & 255;
    var _pc_row = (pcrc >> 8) & 255;
    var _ow_x = (_pc_clm << SHIFT) + (T_SIZE >> 1);
    var _ow_y = (_pc_row << SHIFT) + (T_SIZE >> 1);
    _ow_x -= DRAW_W_;
    _ow_y -= DRAW_H_;
    tile_layer_shift(Tile_DEPTH1, move_x, move_y);
    if (g.anarkhyaOverworld_MAIN && g.anarkhyaOverworld_enabled)
    {
        tile_layer_shift(anarkhya_TILE_DEPTH1, move_x, move_y);
        tile_layer_shift(anarkhya_TILE_DEPTH2, move_x, move_y);
    }
    if (!(dest_dist & _OFF))
    {
        Overworld_refresh_tiles(_ow_x, _ow_y);
    }
}
Overworld_udp();
