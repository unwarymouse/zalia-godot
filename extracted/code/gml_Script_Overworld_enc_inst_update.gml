if (flute_timer)
{
    exit;
}
var _UpdateMovementDir_VER = 1;
_UpdateMovementDir_VER = 2;
var _PC_DIR_SIGN_X = bit_dir(pc_dir & 3);
var _PC_DIR_SIGN_Y = bit_dir(pc_dir & 12);
var _OFF = T_SIZE - 1;
var _pc_clm = (pcrc >> 0) & 255;
var _pc_row = (pcrc >> 8) & 255;
var _target_x = ow_pc_xy(0);
var _target_y = ow_pc_xy(1);
if (BAIT_timer)
{
    _target_x += (BAIT_ow_x - pc_ow_x);
    _target_y += (BAIT_ow_y - pc_ow_y);
}
var _is_new_dir_frame = !(g.counter1 & 15);
var _use_rand = 0;
var _use_rand_count = 0;
var _DG_WIDTH = ds_grid_width(dg_enc_inst);
for (var _i = 0; _i < _DG_WIDTH; _i++)
{
    if (ds_grid_get(dg_enc_inst, _i, 0) && !ds_grid_get(dg_enc_inst, _i, ENC_INST_TMR_IDX))
    {
        var _j = ds_grid_height(dg_enc_inst) - 1;
        while (_j >= 0)
        {
            ds_grid_set(dg_enc_inst, _i, _j, 0);
            _j--;
        }
    }
    if (!ds_grid_get(dg_enc_inst, _i, 0))
    {
        continue;
    }
    if (_is_new_dir_frame)
    {
        _use_rand = 1;
        ds_grid_set(dg_enc_inst, _i, 3, 0);
        ds_grid_set(dg_enc_inst, _i, 4, 0);
        switch (_UpdateMovementDir_VER)
        {
            case 1:
                if (ds_grid_get(dg_enc_inst, _i, 0) != g.ENC_FARY && g.counter1 >= 64)
                {
                    _use_rand = 0;
                    var _x = ds_grid_get(dg_enc_inst, _i, 1);
                    var _y = ds_grid_get(dg_enc_inst, _i, 2);
                    var _DIST = 2 << SHIFT;
                    var _DISTX = abs(_x - _target_x);
                    var _DISTY = abs(_y - _target_y);
                    if (BAIT_timer)
                    {
                        if (_DISTX >= _DISTY)
                        {
                            ds_grid_set(dg_enc_inst, _i, 3, sign_(_x < _target_x));
                        }
                        else
                        {
                            ds_grid_set(dg_enc_inst, _i, 4, sign_(_y < _target_y));
                        }
                    }
                    else if (_DISTY < _DIST)
                    {
                        ds_grid_set(dg_enc_inst, _i, 3, sign_(_x < _target_x));
                    }
                    else if (_DISTX < _DIST)
                    {
                        ds_grid_set(dg_enc_inst, _i, 4, sign_(_y < _target_y));
                    }
                    else
                    {
                        _use_rand = 1;
                    }
                }
                if (_use_rand)
                {
                    var _val = ds_list_find_value(g.dl_RandomOG, 1 + _i);
                    if (!(_val & 4))
                    {
                        ds_grid_set(dg_enc_inst, _i, 3, sign_(_val < 128));
                    }
                    else
                    {
                        ds_grid_set(dg_enc_inst, _i, 4, sign_(_val < 128));
                    }
                }
                break;
            case 2:
                var _DISTX, _DISTY, _x, _y;
                if (ds_grid_get(dg_enc_inst, _i, 0) != g.ENC_FARY && g.counter1 >= 64)
                {
                    _use_rand = 0;
                    _x = ds_grid_get(dg_enc_inst, _i, 1);
                    _y = ds_grid_get(dg_enc_inst, _i, 2);
                    var _DIST = 2 << SHIFT;
                    _DISTX = abs(_x - _target_x);
                    _DISTY = abs(_y - _target_y);
                    if (!BAIT_timer && _DISTX > _DIST && _DISTY > _DIST)
                    {
                        _use_rand = 1;
                    }
                }
                if (_use_rand)
                {
                    var _val = ds_list_find_value(g.dl_RandomOG, 1 + _i);
                    if (!(_val & 4))
                    {
                        ds_grid_set(dg_enc_inst, _i, 3, sign_(_val < 128));
                    }
                    else
                    {
                        ds_grid_set(dg_enc_inst, _i, 4, sign_(_val < 128));
                    }
                }
                else if (_DISTX >= _DISTY)
                {
                    ds_grid_set(dg_enc_inst, _i, 3, sign_(_x < _target_x));
                }
                else
                {
                    ds_grid_set(dg_enc_inst, _i, 4, sign_(_y < _target_y));
                }
                break;
        }
        _use_rand_count += _use_rand;
    }
    ds_grid_set(dg_enc_inst, _i, 1, ds_grid_get(dg_enc_inst, _i, 1) + (ds_grid_get(dg_enc_inst, _i, 3) + move_x));
    ds_grid_set(dg_enc_inst, _i, 2, ds_grid_get(dg_enc_inst, _i, 2) + (ds_grid_get(dg_enc_inst, _i, 4) + move_y));
    if (!Warp_is_warping)
    {
        var _x = ds_grid_get(dg_enc_inst, _i, 1);
        var _y = ds_grid_get(dg_enc_inst, _i, 2);
        var _w = ENC_TRIG_HB_W;
        var _h = ENC_TRIG_HB_H;
        if (!pointInRect(_x, _y, ow_pc_xy(0) - (_w >> 1), ow_pc_xy(1) - (_h >> 1), _w, _h) || g.dev_invState == 2)
        {
        }
        else
        {
            _pc_clm = (pcrc >> 0) & 255;
            _pc_row = (pcrc >> 8) & 255;
            if (dest_dist)
            {
                _pc_clm += _PC_DIR_SIGN_X;
                _pc_row += _PC_DIR_SIGN_Y;
            }
            var _owrc = (_pc_row << 8) | _pc_clm;
            var _rm_name = ds_map_find_value(dm, hex_str(_owrc) + "_Special" + "_Encounter");
            if (!is_undefined(_rm_name))
            {
                pcrc = _owrc;
                exit_owrc = pcrc;
                exit;
            }
            var _tsrc = ds_grid_get(dg_tsrc, _pc_clm, _pc_row);
            if (RandoTSRC_active)
            {
                var _val1 = ds_map_find_value(dm_Rando_TSRC, hex_str(_tsrc));
                if (!is_undefined(_val1))
                {
                    _tsrc = (_val1 >> 2) << 2;
                }
            }
            var _biome = ds_map_find_value(Biome_dm, "_TSRC" + hex_str(_tsrc) + "_Biome");
            if (is_undefined(_biome) || !is_string(_biome) || !val(ds_map_find_value(dm_enc, _biome + "_Has" + "_Encounter" + "_Scene")))
            {
            }
            else
            {
                var _count = 32;
                var _count_j = _count;
                for (var _j = 0; _j < _count_j; _j++)
                {
                    var _count_k = _count;
                    for (var _k = 0; _k < _count_k; _k++)
                    {
                        var _dk = _biome + g.area_name + hex_str(_j + 1) + hex_str(_k);
                        if (is_undefined(ds_map_find_value(dm, _dk + "_Clm")))
                        {
                            if (!_k)
                            {
                                _j = _count_j;
                            }
                            break;
                        }
                        var _ow_clm = val(ds_map_find_value(dm, _dk + "_Clm"));
                        var _ow_row = val(ds_map_find_value(dm, _dk + "_Row"));
                        var _clms = val(ds_map_find_value(dm, _dk + "_Clms"));
                        var _rows = val(ds_map_find_value(dm, _dk + "_Rows"));
                        if (is_in_grid(_pc_clm - _ow_clm, _pc_row - _ow_row, _clms, _rows))
                        {
                            _dk = "_Rm" + _biome + g.area_name + hex_str(_j + 1);
                            _rm_name = ds_map_find_value(dm_enc, _dk);
                            if (is_undefined(_rm_name))
                            {
                                _j = _count_j;
                                break;
                            }
                            g.encounter_type = ds_grid_get(dg_enc_inst, _i, 0);
                            pcrc = (_pc_row << 8) | _pc_clm;
                            exit_owrc = pcrc;
                            enc_reen = _rm_name + "00";
                            exit;
                        }
                    }
                }
            }
        }
    }
}
if (1 && _UpdateMovementDir_VER == 2 && _is_new_dir_frame && !_use_rand_count && !BAIT_timer && !irandom(1))
{
    var _dl_options = ds_list_create();
    for (var _i = 0; _i < _DG_WIDTH; _i++)
    {
        if (ds_grid_get(dg_enc_inst, _i, 0))
        {
            ds_list_add(_dl_options, _i);
        }
    }
    if (ds_list_size(_dl_options))
    {
        ds_list_shuffle(_dl_options);
        var _i = ds_list_find_value(_dl_options, 0);
        ds_grid_set(dg_enc_inst, _i, 1, ds_grid_get(dg_enc_inst, _i, 1) - (ds_grid_get(dg_enc_inst, _i, 3) + move_x));
        ds_grid_set(dg_enc_inst, _i, 2, ds_grid_get(dg_enc_inst, _i, 2) - (ds_grid_get(dg_enc_inst, _i, 4) + move_y));
        ds_grid_set(dg_enc_inst, _i, 3, abs(ds_grid_get(dg_enc_inst, _i, 3)) * sign_(ow_pc_xy(0) < ds_grid_get(dg_enc_inst, _i, 1)));
        ds_grid_set(dg_enc_inst, _i, 4, abs(ds_grid_get(dg_enc_inst, _i, 4)) * sign_(ow_pc_xy(1) < ds_grid_get(dg_enc_inst, _i, 2)));
        ds_grid_set(dg_enc_inst, _i, 1, ds_grid_get(dg_enc_inst, _i, 1) + (ds_grid_get(dg_enc_inst, _i, 3) + move_x));
        ds_grid_set(dg_enc_inst, _i, 2, ds_grid_get(dg_enc_inst, _i, 2) + (ds_grid_get(dg_enc_inst, _i, 4) + move_y));
    }
    ds_list_destroy(_dl_options);
    _dl_options = undefined;
}
