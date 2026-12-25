var _trap_data = undefined;
DEBUG1 = 0;
GO_sprite_init(Smasher_SPRITE1);
facing_dir = 1;
if (!is_undefined(dk_spawn))
{
    attack_speed = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Speed"), attack_speed);
    for (var _i = 1; _i <= 16; _i++)
    {
        var _data = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (is_undefined(_data))
        {
            break;
        }
        var _datakey0 = "_Delay";
        var _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            DELAY_timer = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _datakey0 = "_Trap_Data";
        _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            _trap_data = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
        }
        _datakey0 = "_Trigger_Type";
        _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            Trigger_type = str_hex(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _datakey0 = "_Trigger_Depth";
        _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            Trigger_depth = real(string_copy(_data, _pos, string_length(_data) - (_pos - 1)));
        }
        _datakey0 = "_Trigger_Position";
        _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            var _val1 = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
            Trigger_xl = str_hex(string_copy(_val1, 1, 4));
            Trigger_yt = str_hex(string_copy(_val1, 5, 4));
        }
        _datakey0 = "_Trigger_Size";
        _pos = string_pos(_datakey0, _data);
        if (_pos)
        {
            _pos += string_length(_datakey0);
            var _val1 = string_copy(_data, _pos, string_length(_data) - (_pos - 1));
            Trigger_w = str_hex(string_copy(_val1, 1, 4));
            Trigger_h = str_hex(string_copy(_val1, 5, 4));
        }
    }
}
switch (Trigger_type)
{
    default:
        TriggerHB_w = 32;
        TriggerHB_h = 16;
        TriggerHB_xl = Trigger_xl;
        TriggerHB_yt = Trigger_yt;
        TriggerHB_yt += Trigger_OFFSET1;
        break;
    case 2:
        if (Trigger_depth != 0 && Trigger_w >> 3 && Trigger_h >> 3)
        {
            TriggerHB_w = Trigger_w;
            TriggerHB_h = Trigger_h;
            TriggerHB_xl = Trigger_xl;
            TriggerHB_yt = Trigger_yt;
            TriggerHB_yt += Trigger_OFFSET1;
            var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, Trigger_depth);
            if (_idx != -1)
            {
                Trigger_dg_depth_pi_idx = _idx;
            }
            Trigger_dg_tsrc = ds_grid_create(Trigger_w >> 3, Trigger_h >> 3);
            ds_grid_clear(Trigger_dg_tsrc, (max(0, ds_list_find_index(g.dl_tileset, 10)) << 8) | 180);
            for (var _i = 0; _i < ds_grid_width(Trigger_dg_tsrc); _i++)
            {
                for (var _j = 0; _j < ds_grid_height(Trigger_dg_tsrc); _j++)
                {
                    var _tile_id = tile_layer_find(Trigger_depth, Trigger_xl + (_i << 3), Trigger_yt + (_j << 3));
                    if (_tile_id != -1)
                    {
                        var _ts = tile_get_background(_tile_id);
                        _idx = ds_list_find_index(g.dl_tileset, _ts);
                        if (_idx != -1)
                        {
                            var _tsrc = ((tile_get_top(_tile_id) >> 3) << 4) | (tile_get_left(_tile_id) >> 3);
                            ds_grid_set(Trigger_dg_tsrc, _i, _j, (_idx << 8) | _tsrc);
                        }
                    }
                }
            }
        }
        break;
}
if (!is_undefined(_trap_data))
{
    var _CHAR_COUNT = 4;
    var _i = -1;
    var _W = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    var _H = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    if (_W)
    {
        ww = _W;
        ww_ = ww >> 1;
    }
    if (_H)
    {
        hh = _H;
        hh_ = hh >> 1;
    }
    attack_x_head_start_x = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_x_head_start_y = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_x_head_end_x = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_x_head_end_y = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_y_head_start_x = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_y_head_start_y = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_y_head_end_x = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    attack_y_head_end_y = str_hex(string_copy(_trap_data, (++_i * _CHAR_COUNT) + 1, _CHAR_COUNT));
    SmasherTrap01_init3(attack_speed, attack_x_head_start_x, attack_x_head_start_y, attack_x_head_end_x, attack_x_head_end_y, attack_y_head_start_x, attack_y_head_start_y, attack_y_head_end_x, attack_y_head_end_y);
}
if (attack_x_direction != 0)
{
    spawn_xl = (attack_x_head_start_x + (ww_ * -attack_x_direction)) - ww_;
    spawn_yt = attack_x_head_start_y - hh_;
}
else
{
    spawn_xl = attack_y_head_start_x - ww_;
    spawn_yt = (attack_y_head_start_y + (hh_ * -attack_y_direction)) - hh_;
}
if (DEBUG1)
{
    show_debug_message("SmasherTrap01_init2(). attack_x_head_x=$" + hex_str(attack_x_head_x, 4) + " attack_x_head_y=$" + hex_str(attack_x_head_y, 4) + " attack_x_direction=" + string(attack_x_direction) + " attack_x_distance=$" + hex_str(attack_x_distance, 4) + " attack_x_duration=$" + hex_str(attack_x_duration, 4));
    show_debug_message("SmasherTrap01_init2(). attack_y_head_x=$" + hex_str(attack_y_head_x, 4) + " attack_y_head_y=$" + hex_str(attack_y_head_y, 4) + " attack_y_direction=" + string(attack_y_direction) + " attack_y_distance=$" + hex_str(attack_y_distance, 4) + " attack_y_duration=$" + hex_str(attack_y_duration, 4));
    show_debug_message("");
    show_debug_message("SmasherTrap01_init2(). BodyHB_xoff=" + string(BodyHB_xoff) + " BodyHB_yoff=" + string(BodyHB_yoff) + " BodyHB_w$=" + hex_str(BodyHB_w, 4) + " BodyHB_h$=" + hex_str(BodyHB_h, 4) + " ww=$" + hex_str(ww, 4) + " hh=$" + hex_str(hh, 4) + " spawn_xl=$" + hex_str(spawn_xl, 4) + " spawn_yt=$" + hex_str(spawn_yt, 4) + " xl=$" + hex_str(xl, 4) + " yt=$" + hex_str(yt, 4) + " Trigger_xl=$" + hex_str(Trigger_xl, 4) + " Trigger_yt=$" + hex_str(Trigger_yt, 4));
    show_debug_message("");
    show_debug_message("");
    show_debug_message("");
}
switch (ver)
{
    case 1:
        break;
    case 2:
        Wall_dg_tsrc = ds_grid_create(0, 0);
        sprite_index_xoff = ww_;
        sprite_index_yoff = hh_;
        if (attack_x_direction != 0)
        {
            spawn_xl = (attack_x_head_start_x + (ww_ * -attack_x_direction)) - ww_;
            spawn_yt = attack_x_head_start_y - hh_;
        }
        else
        {
            spawn_xl = attack_y_head_start_x - ww_;
            spawn_yt = (attack_y_head_start_y + (hh_ * -attack_y_direction)) - hh_;
        }
        set_xy(id, spawn_xl + ww_, spawn_yt + hh_);
        var _i = ds_list_size(g.dl_TILE_DEPTH_NAMES) - 1;
        while (_i >= 0)
        {
            var _datakey0 = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
            var _depth = ds_map_find_value(g.dm_TILE_DEPTH, _datakey0);
            var _layer_name = ds_map_find_value(g.dm_tile_file, _datakey0 + "_Depth" + "_Layer" + "_Name");
            if (!is_undefined(_depth) && !is_undefined(_layer_name) && string_pos("FGWALL", _layer_name))
            {
                if ((attack_x_direction != 0 && tile_layer_find(_depth, attack_x_head_start_x - attack_x_direction, attack_x_head_start_y) != -1) || (attack_y_direction != 0 && tile_layer_find(_depth, attack_y_head_start_x, attack_y_head_start_y - attack_y_direction) != -1))
                {
                    FGWALL_depth = _depth;
                    GO_depth_init(FGWALL_depth - 3);
                    break;
                }
            }
            _i--;
        }
        if (FGWALL_depth != 0)
        {
            var _tile_id;
            if (attack_x_direction != 0)
            {
                _tile_id = tile_layer_find(FGWALL_depth, attack_x_head_start_x - attack_x_direction, attack_x_head_start_y);
            }
            else
            {
                _tile_id = tile_layer_find(FGWALL_depth, attack_y_head_start_x, attack_y_head_start_y - attack_y_direction);
            }
            if (_tile_id != -1)
            {
                var _Wall_DEFAULT_TSRC = (max(0, ds_list_find_index(g.dl_tileset, 10)) << 8) | 180;
                var _CLMS0 = ww >> 3;
                var _ROWS0 = hh >> 3;
                ds_grid_resize(Wall_dg_tsrc, _CLMS0, _ROWS0);
                ds_grid_clear(Wall_dg_tsrc, _Wall_DEFAULT_TSRC);
                var _COUNT1;
                if (attack_x_direction != 0)
                {
                    _COUNT1 = min(4, _CLMS0 - 2) & 14;
                }
                else
                {
                    _COUNT1 = min(4, _ROWS0 - 2) & 14;
                }
                var _CLMA, _ROWA;
                if (attack_x_direction != 0)
                {
                    var _xl = g.rm_w * !attack_x_direction;
                    _xl = clamp(_xl, spawn_xl, spawn_xl + ww);
                    _CLMA = abs(_xl - spawn_xl) >> 3;
                    _ROWA = 0;
                }
                else
                {
                    var _yt = g.rm_h * !attack_y_direction;
                    _yt = clamp(_yt, spawn_yt, spawn_yt + hh);
                    _CLMA = 0;
                    _ROWA = abs(_yt - spawn_yt) >> 3;
                }
                var _CLMB = (spawn_xl + (_CLMA << 3)) >> 3;
                var _ROWB = (spawn_yt + (_ROWA << 3)) >> 3;
                for (_i = 0; _i < _CLMS0; _i++)
                {
                    for (var _j = 0; _j < _ROWS0; _j++)
                    {
                        var _xl = spawn_xl + (_i << 3);
                        if (_xl < 0 || _xl >= g.rm_w)
                        {
                            var _clms = _COUNT1 - (abs(_i - _CLMA) % _COUNT1);
                            _xl = (_CLMB << 3) + ((_clms << 3) * sign_(_xl < 0));
                        }
                        var _yt = spawn_yt + (_j << 3);
                        if (_yt < 0 || _yt >= g.rm_h)
                        {
                            var _rows = _COUNT1 - (abs(_j - _ROWA) % _COUNT1);
                            _yt = (_ROWB << 3) + ((_rows << 3) * sign_(_yt < 0));
                        }
                        _tile_id = tile_layer_find(FGWALL_depth, _xl, _yt);
                        if (_tile_id != -1)
                        {
                            var _ts = tile_get_background(_tile_id);
                            var _idx = ds_list_find_index(g.dl_tileset, _ts);
                            if (_idx != -1)
                            {
                                var _tsrc = ((tile_get_top(_tile_id) >> 3) << 4) | (tile_get_left(_tile_id) >> 3);
                                ds_grid_set(Wall_dg_tsrc, _i, _j, (_idx << 8) | _tsrc);
                            }
                        }
                    }
                }
            }
            else
            {
                show_debug_message("SmasherTrap01_init2(). !!!! Did not find tile at head start xy  !!!!");
            }
        }
        break;
}
set_xy(id, spawn_xl + ww_, spawn_yt + hh_);
BodyHB_w = ww;
BodyHB_h = hh;
solid_type = 1;
add_to_solid_inst_list(id);
if (DEBUG1)
{
    show_debug_message("SmasherTrap01_init2(). attack_x_head_x=$" + hex_str(attack_x_head_x, 4) + " attack_x_head_y=$" + hex_str(attack_x_head_y, 4) + " attack_x_direction=" + string(attack_x_direction) + " attack_x_distance=$" + hex_str(attack_x_distance, 4) + " attack_x_duration=$" + hex_str(attack_x_duration, 4));
    show_debug_message("SmasherTrap01_init2(). attack_y_head_x=$" + hex_str(attack_y_head_x, 4) + " attack_y_head_y=$" + hex_str(attack_y_head_y, 4) + " attack_y_direction=" + string(attack_y_direction) + " attack_y_distance=$" + hex_str(attack_y_distance, 4) + " attack_y_duration=$" + hex_str(attack_y_duration, 4));
    show_debug_message("");
    show_debug_message("SmasherTrap01_init2(). BodyHB_xoff=" + string(BodyHB_xoff) + " BodyHB_yoff=" + string(BodyHB_yoff) + " BodyHB_w$=" + hex_str(BodyHB_w, 4) + " BodyHB_h$=" + hex_str(BodyHB_h, 4) + " ww=$" + hex_str(ww, 4) + " hh=$" + hex_str(hh, 4) + " spawn_xl=$" + hex_str(spawn_xl, 4) + " spawn_yt=$" + hex_str(spawn_yt, 4) + " xl=$" + hex_str(xl, 4) + " yt=$" + hex_str(yt, 4) + " Trigger_xl=$" + hex_str(Trigger_xl, 4) + " Trigger_yt=$" + hex_str(Trigger_yt, 4));
}
