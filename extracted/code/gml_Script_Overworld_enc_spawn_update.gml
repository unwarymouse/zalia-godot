if (flute_timer)
{
    exit;
}
if (BAIT_timer)
{
    BAIT_timer--;
}
if (mot && mot != MOT_WALK)
{
    exit;
}
var _pc_clm = (pcrc >> 0) & 255;
var _pc_row = (pcrc >> 8) & 255;
if (enc_spawn_timer)
{
    if (pc_step_counter)
    {
        exit;
    }
    var _data = ds_grid_get(dg_area, _pc_clm, _pc_row);
    var _idx = (_data >> 0) & 255;
    var _num = (_data >> 8) & 255;
    if (_idx >= 0 && _idx <= (ds_list_size(g.dl_AREA_NAME) - 1) && (ds_list_find_value(g.dl_AREA_NAME, _idx) + hex_str(_num)) == "_WestA_01")
    {
        exit;
    }
}
var _ow_clm = _pc_clm;
var _ow_row = _pc_row;
if (dest_dist)
{
    _ow_clm += bit_dir(pc_dir & 3);
    _ow_row += bit_dir(pc_dir & 12);
}
var _tsrc = ds_grid_get(dg_tsrc, _ow_clm, _ow_row);
if (RandoTSRC_active)
{
    var _val1 = ds_map_find_value(dm_Rando_TSRC, hex_str(_tsrc));
    if (!is_undefined(_val1))
    {
        _tsrc = (_val1 >> 2) << 2;
    }
}
var _BIOME = ds_map_find_value(Biome_dm, "_TSRC" + hex_str(_tsrc) + "_Biome");
if (is_undefined(_BIOME) || !val(ds_map_find_value(dm_enc, _BIOME + "_Can" + "_Spawn" + "_EncounterInstance")))
{
    exit;
}
var _BIOME_NUM = ds_map_find_value(Biome_dm, _BIOME + "_Biome" + "_Num");
if (is_undefined(_BIOME_NUM))
{
    exit;
}
if (pc_step_counter)
{
    enc_spawn_timer = val(ds_map_find_value(dm_enc, _BIOME + "_Spawn" + "_Cooldown"));
}
var _obj_id_idx1 = 0;
var _obj_id_idx2 = 3;
var _rand_idx = 1;
var _COUNT1 = val(ds_map_find_value(dm_enc, _BIOME + "_Spawn" + "_Chance" + "_Count"));
for (var _i = 0; _i < _COUNT1; _i++)
{
    _obj_id_idx1 = _i;
    if (ds_list_find_value(g.dl_RandomOG, _rand_idx) >= val(ds_map_find_value(dm_enc, _BIOME + "_Spawn" + "_Chance" + hex_str(_i + 1))))
    {
        break;
    }
}
_obj_id_idx1 &= 3;
var _idx_xy = _BIOME == "_FIELD" || _BIOME == "_DESER" || _BIOME == "_SWAMP" || _BIOME == "_BEACH";
_idx_xy = _idx_xy << 2;
_idx_xy |= 3;
_rand_idx++;
var _enemy_spawned = 0;
var _DIST = 2 << SHIFT;
var _a = 3;
var _count = ds_grid_width(dg_enc_inst);
for (var _i = 0; _i < _count; _i++)
{
    if (ds_grid_get(dg_enc_inst, _i, 0))
    {
        continue;
    }
    if ((ds_list_find_value(g.dl_RandomOG, _rand_idx) & 3) == _a)
    {
        _obj_id_idx2--;
        _idx_xy--;
        _a--;
        if (_a < 0)
        {
            break;
        }
        else
        {
            continue;
        }
    }
    ds_grid_set(dg_enc_inst, _i, 0, ds_grid_get(dg_enc_obj_id_spawn_data_2, _obj_id_idx1, _obj_id_idx2));
    if (!_enemy_spawned)
    {
        _enemy_spawned = isVal(ds_grid_get(dg_enc_inst, _i, 0), g.ENC_WEAK, g.ENC_STRG);
        enc_objs_spawned_count += _enemy_spawned;
        if (_enemy_spawned && f.items & 2048 && !BAIT_timer && BAIT_countdown)
        {
            BAIT_countdown--;
        }
    }
    if (_enemy_spawned && f.items & 2048 && !BAIT_timer && !BAIT_countdown && (!mot || mot == MOT_WALK))
    {
        BAIT_countdown = 3;
        if (!irandom(3))
        {
            BAIT_countdown += sign_(!irandom(1));
        }
        BAIT_timer = BAIT_DURATION1;
        BAIT_owrc = pcrc;
        BAIT_owrc += ((abs(bit_dir(pc_dir & 3)) << 0) * -bit_dir(pc_dir & 3));
        BAIT_owrc += ((abs(bit_dir(pc_dir & 12)) << 8) * -bit_dir(pc_dir & 12));
        BAIT_ow_x = ((BAIT_owrc >> 0) & 255) << SHIFT;
        BAIT_ow_y = ((BAIT_owrc >> 8) & 255) << SHIFT;
        BAIT_ow_x += (T_SIZE >> 1);
        BAIT_ow_y += (T_SIZE >> 1);
    }
    var _val;
    if (_idx_xy & 4)
    {
        _val = _DIST + 32;
    }
    else
    {
        _val = _DIST;
    }
    _val *= sign_(_idx_xy & 2);
    if (BAIT_timer && isVal(ds_grid_get(dg_enc_inst, _i, 0), g.ENC_WEAK, g.ENC_STRG))
    {
        if (_idx_xy & 1)
        {
            _val = abs(_val) * sign_(BAIT_ow_x - pc_ow_x);
        }
        else
        {
            _val = abs(_val) * sign_(BAIT_ow_y - pc_ow_y);
        }
    }
    ds_grid_set(dg_enc_inst, _i, 1, ow_pc_xy(0));
    if (_idx_xy & 1)
    {
        ds_grid_set(dg_enc_inst, _i, 1, ds_grid_get(dg_enc_inst, _i, 1) + _val);
    }
    ds_grid_set(dg_enc_inst, _i, 2, ow_pc_xy(1));
    if (!(_idx_xy & 1))
    {
        ds_grid_set(dg_enc_inst, _i, 2, ds_grid_get(dg_enc_inst, _i, 2) + _val);
    }
    ds_grid_set(dg_enc_inst, _i, 3, 0);
    ds_grid_set(dg_enc_inst, _i, 4, 0);
    ds_grid_set(dg_enc_inst, _i, ENC_INST_TMR_IDX, val(ds_map_find_value(dm_enc, _BIOME + "_EncounterInstance" + "_Duration")));
    _obj_id_idx2--;
    _idx_xy--;
    _a--;
    if (!(_a + 1))
    {
        break;
    }
}
