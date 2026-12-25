show_debug_message("Overworld_Room_Start()");
if (g.room_type != "C")
{
    exit;
}
room_width = DRAW_W;
room_height = DRAW_H;
view_xview[0] = CAM_X;
view_yview[0] = CAM_Y;
exit_owrc = 0;
pc_x_scale = 1;
mot = 0;
dest_dist = 0;
pc_step_counter = 1;
move_spd = 0;
move_x = 0;
move_y = 0;
move_speed = 0;
move_distance = 0;
flute_timer = 0;
Warp_state = 0;
Warp_is_warping = 0;
Warp_timer = 0;
Warp_owrc = 0;
Warp_x = 0;
Warp_y = 0;
Warp_yoff = 0;
Warp_speed = 0;
Warp_destination_num = 0;
BAIT_timer = 0;
BAIT_owrc = 0;
BAIT_ow_x = 0;
BAIT_ow_y = 0;
enc_spawn_timer = 8;
enc_spawn_timer += enc_spawn_timer_add;
enc_spawn_timer_add = 0;
ds_grid_clear(dg_enc_inst, 0);
enc_reen = undefined;
if (!pc_dir)
{
    pc_dir = 1;
}
if (room == 15)
{
    global.can_rando_ow_tsrc = 0;
    ds_map_clear(dm_Rando_TSRC);
}
pcrc_spawn = pcrc;
pcrc_map = pcrc;
var _PC_CLM = (pcrc >> 0) & 255;
var _PC_ROW = (pcrc >> 8) & 255;
var _ow_x = ((_PC_CLM << SHIFT) + (T_SIZE >> 1)) - DRAW_W_;
var _ow_y = ((_PC_ROW << SHIFT) + (T_SIZE >> 1)) - DRAW_H_;
Overworld_refresh_tiles(_ow_x, _ow_y);
change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(ENC_PI), string_length(ENC_PAL), ENC_PAL));
WaterSparkle_refresh(pcrc);
ds_grid_clear(TreasureMaps_dg, 0);
if (f.items & 25165824)
{
    var _dg_map_HEIGHT = ds_grid_height(TreasureMaps_dg);
    ds_grid_resize(TreasureMaps_dg, 0, _dg_map_HEIGHT);
    var _i = ds_list_size(g.dl_MapItem_ITEM_IDS) - 1;
    for (; _i >= 0; _i--)
    {
        var _item_id = ds_list_find_value(g.dl_MapItem_ITEM_IDS, _i);
        var _item_type = string(val(ds_map_find_value(g.dm_spawn, _item_id + "_Item" + "_Type")));
        if (_item_type == "_KEY")
        {
            if (!val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations")) || !g.RandoKeys_MAP_items_show_keys)
            {
                continue;
            }
        }
        var _map_num = val(ds_map_find_value(g.dm_spawn, _item_id + "_Map" + "_Num"));
        if ((_map_num == 1 && f.items & 8388608) || (_map_num == 2 && f.items & 16777216))
        {
            var _datakey = _item_id + "_Spawn" + "_Datakey";
            switch (_item_type)
            {
                case "_HEART":
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
                    {
                        _datakey += "_Randomized";
                    }
                    break;
                case "_MAGIC":
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
                    {
                        _datakey += "_Randomized";
                    }
                    break;
                case "_1UP":
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
                    {
                        _datakey += "_Randomized";
                    }
                    break;
                case "_Kakusu":
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Kakusu_Locations")))
                    {
                        _datakey += "_Randomized";
                    }
                    break;
                case "_KEY":
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations")))
                    {
                        _datakey += "_Randomized";
                    }
                    break;
            }
            var _spawn_datakey = ds_map_find_value(g.dm_spawn, _datakey);
            var _qual_quests = val(ds_map_find_value(g.dm_spawn, _item_id + "_Qualified" + "_Quest" + "_Nums"), hex_str(f.quest_num));
            if (string_pos(hex_str(f.quest_num), _qual_quests) && !is_undefined(_spawn_datakey))
            {
                if (string_pos("_Kakusu", _item_id))
                {
                    if (val(ds_map_find_value(f.dm_kakusu, _spawn_datakey)))
                    {
                        continue;
                    }
                }
                else if (item_acquired(_item_id))
                {
                    continue;
                }
                var _rm_name = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Rm" + "_Name"), "undefined");
                var _owrc = ((OW_ROWS >> 1) & 255) << 8;
                _owrc |= (((OW_CLMS >> 1) & 255) << 0);
                _owrc = val(ds_map_find_value(g.dm_spawn, "_OWRC_North_Palace01"), _owrc);
                _owrc += 8;
                _owrc -= 1024;
                _owrc = val(ds_map_find_value(g.dm_rm, _rm_name + "_OWRC"), _owrc);
                _owrc = val(ds_map_find_value(f.dm_rando, _rm_name + "_OWRC"), _owrc);
                _ow_x = (((_owrc >> 0) & 255) << 4) + 8;
                _ow_y = (((_owrc >> 8) & 255) << 4) + 8;
                ds_grid_resize(TreasureMaps_dg, ds_grid_width(TreasureMaps_dg) + 1, _dg_map_HEIGHT);
                _idx = ds_grid_width(TreasureMaps_dg) - 1;
                ds_grid_set(TreasureMaps_dg, _idx, 0, _spawn_datakey);
                ds_grid_set(TreasureMaps_dg, _idx, 1, _owrc);
                ds_grid_set(TreasureMaps_dg, _idx, 2, _ow_x);
                ds_grid_set(TreasureMaps_dg, _idx, 3, _ow_y);
                ds_grid_set(TreasureMaps_dg, _idx, 4, val(ds_map_find_value(g.dm_spawn, _item_id + "_Object")));
                ds_grid_set(TreasureMaps_dg, _idx, 6, val(ds_map_find_value(g.dm_spawn, _item_id + "_Map" + "_Num")));
                ds_grid_set(TreasureMaps_dg, _idx, 7, _item_id);
                ds_grid_set(TreasureMaps_dg, _idx, 8, _item_type);
                ds_grid_set(TreasureMaps_dg, _idx, 9, 0);
            }
        }
    }
}
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
{
    var _dm1 = ds_map_create();
    var _c1 = 0;
    ds_map_clear(dm_rando_locations);
    var _count = val(ds_map_find_value(f.dm_rando, "_Total_Location_Count"));
    for (var _i = 1; _i <= _count; _i++)
    {
        _c1 = 0;
        var _acquired = 0;
        var _datakey = "_Location" + hex_str(_i);
        var _item_id = ds_map_find_value(f.dm_rando, _datakey + "_Item" + "_ID" + "_Randomized");
        if (!is_undefined(_item_id))
        {
            var _item_type = string(val(ds_map_find_value(g.dm_spawn, _item_id + "_Item" + "_Type")));
            switch (_item_type)
            {
                default:
                    _c1 = 1;
                    break;
                case "_PBAG":
                    _c1 = val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_PBAG_Locations"));
                    break;
                case "_KEY":
                    _c1 = val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations"));
                    break;
            }
            if (_c1)
            {
                var _spawn_datakey = ds_map_find_value(g.dm_spawn, _item_id + "_Spawn" + "_Datakey" + "_Randomized");
                if (!is_undefined(_spawn_datakey))
                {
                    var _rm_name = ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Rm" + "_Name");
                    if (!is_undefined(_rm_name))
                    {
                        var _owrc = ds_map_find_value(g.dm_rm, _rm_name + "_OWRC");
                        _owrc = val(ds_map_find_value(f.dm_rando, _rm_name + "_OWRC"), _owrc);
                        if (!is_undefined(_owrc))
                        {
                            var _owrc_ = hex_str(_owrc);
                            _acquired = sign(item_acquired(_item_id));
                            ds_map_set(dm_rando_locations, _datakey + "_OWRC", _owrc);
                            ds_map_set(dm_rando_locations, _datakey + "_Acquired", _acquired);
                            var _count1 = val(ds_map_find_value(dm_rando_locations, _owrc_ + "_Item" + "_Count")) + 1;
                            ds_map_set(dm_rando_locations, _owrc_ + "_Item" + "_Count", _count1);
                            var _count2 = val(ds_map_find_value(dm_rando_locations, _owrc_ + "_Acquired" + "_Count")) + _acquired;
                            ds_map_set(dm_rando_locations, _owrc_ + "_Acquired" + "_Count", _count2);
                            if (is_undefined(ds_map_find_value(_dm1, _owrc_)))
                            {
                                ds_map_set(_dm1, _owrc_, 0);
                            }
                            if (string_pos("_PBAG", _item_id))
                            {
                                ds_map_set(_dm1, _owrc_, ds_map_find_value(_dm1, _owrc_) | 256);
                            }
                            else if (string_pos("_KEY", _item_id))
                            {
                                ds_map_set(_dm1, _owrc_, ds_map_find_value(_dm1, _owrc_) | 16);
                            }
                            else
                            {
                                ds_map_set(_dm1, _owrc_, ds_map_find_value(_dm1, _owrc_) | 1);
                            }
                            if (bitCount(val(ds_map_find_value(_dm1, _owrc_))) > 1)
                            {
                                ds_map_set(dm_rando_locations, _owrc_ + "_Varied", 1);
                            }
                        }
                    }
                }
            }
        }
    }
    ds_map_destroy(_dm1);
    _dm1 = undefined;
}
var _all_conditions_met = 1;
for (var _i = 1; _i <= 6; _i++)
{
    var _dk1 = "_Dungeon" + hex_str(_i);
    var _datakey = _dk1 + "_FullCleared";
    if (!val(ds_map_find_value(f.dm_quests, _datakey)))
    {
        _all_conditions_met = crystal_is_placed(_i);
        if (_all_conditions_met)
        {
            var _dk2 = _dk1 + "_Item";
            var _count1 = val(ds_map_find_value(g.dm_spawn, _dk2 + "_Count"));
            if (_count1)
            {
                for (var _j = 1; _j <= _count1; _j++)
                {
                    if (!_all_conditions_met)
                    {
                        break;
                    }
                    var _dk3 = _dk2 + hex_str(_j);
                    var _spawn_datakey = ds_map_find_value(g.dm_spawn, _dk3 + "_SpawnDatakey");
                    if (!is_undefined(_spawn_datakey))
                    {
                        _spawn_datakey = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Spawn" + "_Datakey" + "_Randomized"), _spawn_datakey);
                        var _item_id = ds_map_find_value(g.dm_spawn, _dk3 + "_Item" + "_ID");
                        _item_id = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Item" + "_ID" + "_Randomized"), _item_id);
                        if (!is_undefined(_item_id) && val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Dungeon" + "_Num")) == _i)
                        {
                            var _item_type = ds_map_find_value(g.dm_spawn, _item_id + "_Item" + "_Type");
                            if (!is_undefined(_item_type))
                            {
                                switch (_item_type)
                                {
                                    default:
                                        _all_conditions_met = item_acquired(_item_id);
                                        break;
                                    case "_HEART":
                                        _all_conditions_met = item_acquired(_item_id);
                                        break;
                                    case "_MAGIC":
                                        _all_conditions_met = item_acquired(_item_id);
                                        break;
                                    case "_Kakusu":
                                        _all_conditions_met = val(ds_map_find_value(f.dm_kakusu, _spawn_datakey));
                                        break;
                                }
                            }
                        }
                    }
                }
            }
        }
        if (_all_conditions_met)
        {
            ds_map_set(f.dm_quests, _datakey, 1);
        }
    }
}
