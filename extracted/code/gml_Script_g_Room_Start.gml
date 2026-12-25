repeat (2)
{
    show_debug_message("");
}
show_debug_message("g_Room_Start()    " + room_get_name(room));
if (room == rmB_FileSelect && !instance_exists(FileSelect))
{
    instance_create(0, 0, FileSelect);
}
var _i = ds_grid_width(dg_YxY_) - 1;
while (_i >= 0)
{
    ds_grid_set(dg_YxY_, _i, 0, choose(647, 648, 649, 649, 650, 650, 651, 652, 653, 654, 655, 656, 657, 658, 659, 660, 661));
    ds_grid_set(dg_YxY_, _i, 1, sign_(irandom(31)));
    ds_grid_set(dg_YxY_, _i, 2, sign_(irandom(31)));
    _i--;
}
room_speed = 60;
global.Room_frame_count = 0;
global.OverworldSoftlock_timer = 0;
if (room == rmB_Title || room == rmB_FileSelect)
{
    global.QuestTimer_state = 0;
}
global.ViewCatchUp_state = 0;
global.ViewCatchUp_move_x = 0;
global.ViewCatchUp_move_y = 0;
global.ViewCatchUp_x_duration = 0;
global.ViewCatchUp_y_duration = 0;
global.ViewCatchUp_x_time = 0;
global.ViewCatchUp_y_time = 0;
global.ViewCatchUp_x_start = 0;
global.ViewCatchUp_y_start = 0;
global.ViewCatchUp_x_end = 0;
global.ViewCatchUp_y_end = 0;
global.ViewCatchUp_x_distance = 0;
global.ViewCatchUp_y_distance = 0;
var _val = room_get_name(room);
room_type = string_char_at(_val, string_pos("_", _val) - 1);
var _ROOM_A = room_is_type("A");
var _ROOM_B = room_is_type("B");
var _ROOM_C = room_is_type("C");
var _ROOM_B1 = room == rmB_Title;
var _rm_name_PREV = rm_name;
var _dungeon_num_PREV = get_dungeon_num(_rm_name_PREV);
var _town_num_PREV = get_town_num(_rm_name_PREV);
var _area_name_PREV = area_name;
var _room_PREV = 0;
switch (room)
{
    case rmB_Title:
        coming_from = coming_from_FILE;
        break;
    case rmB_FileSelect:
        coming_from = coming_from_FILE;
        break;
    case rmB_ContinueSave:
        coming_from = coming_from_CONT;
        break;
    case rmB_Death:
        coming_from = coming_from_DEAD;
        break;
    default:
        _num = val(ds_map_find_value(dm_room_history, "_Counter"));
        if (_num)
        {
            _room_PREV = val(ds_map_find_value(dm_room_history, hex_str(_num) + "_Room_idx"));
            var _ROOM_TYPE = string_char_at(room_get_name(_room_PREV), 3);
            switch (_ROOM_TYPE)
            {
                case "A":
                    coming_from = coming_from_RM_A;
                    break;
                case "C":
                    coming_from = coming_from_RM_C;
                    break;
            }
        }
        break;
}
if (_ROOM_A)
{
    if (coming_from == coming_from_FILE)
    {
        f.reen = f.reen_new_run;
    }
    else if (coming_from == coming_from_CONT)
    {
        f.reen = get_continue_reen();
    }
}
dungeon_num = 0;
dungeon_name = undefined;
town_num = 0;
town_name = undefined;
if (_ROOM_A)
{
    area_name = string_copy(f.reen, 1, string_length("_WestA_"));
    rm_num = str_hex(string_copy(f.reen, string_length("_WestA_") + 1, 2));
    rm_name = area_name + hex_str(rm_num);
    dungeon_num = get_dungeon_num(rm_name);
    dungeon_name = ds_map_find_value(dm_dungeon, "_Dungeon" + hex_str(dungeon_num) + "_Name");
    town_num = get_town_num(rm_name);
    town_name = ds_map_find_value(dm_town, "_Town_Name" + hex_str(town_num));
}
else if (_ROOM_B1)
{
    rm_name = "_Title_00";
    var _len = string_length(rm_name);
    area_name = string_copy(rm_name, 1, _len - 2);
    rm_num = str_hex(string_copy(rm_name, _len - 1, 2));
}
var _scene_used = rm_name;
if (global.SceneRando_enabled)
{
    _SceneRando_scene = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + rm_name), _scene_used);
    _scene_used = _SceneRando_scene;
}
var _SCENE_IS_RANDOMIZED = global.SceneRando_enabled && _SceneRando_scene != rm_name;
var _DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, rm_name + "_Dungeon" + "_Num"), dungeon_num);
if (_ROOM_A)
{
    if (town_num && !is_undefined(town_name))
    {
        var _TOWN_NAME = val(ds_map_find_value(f.dm_rando, rm_name + "_Overworld" + "_Town" + "_Name"), town_name);
        ds_map_set(f.dm_quests, "_Warp_Qualified", 1);
        ds_map_set(f.dm_quests, "_Warp_Qualified" + _TOWN_NAME, 1);
    }
}
if (coming_from == coming_from_FILE)
{
    ds_map_clear(dm_room_history);
}
ds_map_set(dm_room_history, "_Counter", val(ds_map_find_value(dm_room_history, "_Counter")) + 1);
var _num = hex_str(ds_map_find_value(dm_room_history, "_Counter"));
ds_map_set(dm_room_history, _num + "_Room_idx", room);
ds_map_set(dm_room_history, _num + "_RmName", rm_name);
ds_map_set(dm_room_history, _num + "_Area_ID", area_name);
ds_map_set(dm_room_history, _num + "_reen", f.reen);
if (_ROOM_A)
{
    ds_map_set(dm_room_history, "_Last_RmA_Datakey", _num);
}
_num = val(ds_map_find_value(dm_room_history, "_Counter"));
var _MAX_SCENES = 256;
if (_MAX_SCENES < _num)
{
    _num -= _MAX_SCENES;
    var _dk = hex_str(_num) + "_Room_idx";
    if (!is_undefined(ds_map_find_value(dm_room_history, _dk)))
    {
        ds_map_delete(dm_room_history, _dk);
    }
    _dk = hex_str(_num) + "_RmName";
    if (!is_undefined(ds_map_find_value(dm_room_history, _dk)))
    {
        ds_map_delete(dm_room_history, _dk);
    }
    _dk = hex_str(_num) + "_Area_ID";
    if (!is_undefined(ds_map_find_value(dm_room_history, _dk)))
    {
        ds_map_delete(dm_room_history, _dk);
    }
    _dk = hex_str(_num) + "_reen";
    if (!is_undefined(ds_map_find_value(dm_room_history, _dk)))
    {
        ds_map_delete(dm_room_history, _dk);
    }
}
if (coming_from == coming_from_FILE)
{
    ds_map_clear(dm_exit_leave_history);
}
else
{
    _num = val(ds_map_find_value(dm_exit_leave_history, "_Counter"));
    var _MAX_EXITS = 256;
    if (_MAX_EXITS < _num)
    {
        _num -= _MAX_EXITS;
        var _dk = hex_str(_num) + "_Exit" + "_Name";
        if (!is_undefined(ds_map_find_value(dm_exit_leave_history, _dk)))
        {
            ds_map_delete(dm_exit_leave_history, _dk);
        }
    }
}
ds_list_clear(dl_solid_inst);
ds_list_clear(dl_pal_swap_depths);
ds_grid_resize(dg_anim_liquid, 0, ds_grid_height(dg_anim_liquid));
ds_grid_clear(dg_anim_liquid, 0);
ds_grid_resize(dg_anim_clouds, 0, ds_grid_height(dg_anim_clouds));
ds_grid_clear(dg_anim_clouds, 0);
if (BackgroundTileAnimations_VER)
{
    ds_list_clear(dl_scene_anims);
}
view_lock = 0;
view_lock_rm = 0;
view_lock_boss = 0;
dialogue_source = -4;
FallScene_timer = FallScene_INACTIVE;
rm_brightness = 0;
if (_ROOM_A && !val(ds_map_find_value(f.dm_quests, "_Quest_Started")))
{
    ds_map_set(f.dm_quests, "_Quest_Started", 1);
    spell_selected = 1;
    spell_ready = 0;
    spell_cast_this_frame = 0;
    spells_active = 0;
    kill_count1 = 0;
    kill_count2 = 0;
}
if (room == rmB_NextLife && coming_from == coming_from_FILE)
{
    overworld_paused = 0;
    rm_ow_dir = 0;
    leave_rm_x = 0;
    leave_rm_y = 0;
    encounter_type = 0;
    in_safe_encounter = 0;
    pc_lock = 0;
    control1_timer = 0;
    boss_stun_timer = 0;
    StatRestore_timer_hp = 0;
    StatRestore_timer_mp = 0;
    spell_selected = 1;
    spell_ready = 0;
    spell_cast_this_frame = 0;
    spells_active = 0;
    cutscene = 0;
    cutscene_ctr = 0;
    cutscene_part = 0;
    cutscene_timer = 0;
    cutscene_house_built = 0;
    kill_count1 = 0;
    kill_count2 = 0;
}
global.pc.Disguise_enabled = 0;
if (_ROOM_A && !is_undefined(town_name))
{
    if (town_name == "_Bulblin")
    {
        if (f.items & 512)
        {
            global.pc.Disguise_enabled = 1;
        }
    }
    else if (global.Halloween1_enabled)
    {
        if (town_name == "_Rauru" || town_name == "_Ruto" || town_name == "_Saria" || town_name == "_Mido" || town_name == "_Nabooru" || town_name == "_Darunia" || town_name == "_New_Kasuto")
        {
            global.pc.Disguise_enabled = 1;
        }
    }
}
file_data_quest_num = 1;
if (_ROOM_A && f.quest_num > 1)
{
    _datakey = _scene_used + "_FileName" + "_Quest" + "02";
    if (!is_undefined(ds_map_find_value(dm_rm, _datakey)) || !is_undefined(ds_map_find_value(f.dm_rando, _datakey)))
    {
        file_data_quest_num = 2;
    }
}
if (FileCleaning01_STATE && _ROOM_A && rm_name == FileCleaning01_rm_name)
{
    var _file_name = ds_map_find_value(FileCleaning01_dm, "_Tile_File" + hex_str(FileCleaning01_current_data_id) + "_Name");
    if (!is_undefined(_file_name))
    {
        _file_name = "rm_tile_data/" + string_copy(_file_name, 1, 5) + "/" + _file_name;
        if (file_exists(_file_name))
        {
            var _FILE = file_text_open_read(_file_name);
            var _data = "";
            while (!file_text_eof(_FILE))
            {
                _data += file_text_readln(_FILE);
            }
            file_text_close(_FILE);
            dm_tile_file = json_decode(_data);
            show_debug_message("FileCleaning01: " + _file_name);
        }
    }
}
else if (_ROOM_A || _ROOM_B1)
{
    var _DATA = rm_get_file_data(_scene_used, file_data_quest_num);
    if (is_undefined(_DATA))
    {
        _DATA = rm_get_file_data(_rm_name_PREV, file_data_quest_num);
    }
    if (is_undefined(_DATA))
    {
        _DATA = rm_get_file_data("_WestA_00", file_data_quest_num);
    }
    if (!is_undefined(_DATA))
    {
        dm_tile_file = json_decode(_DATA);
    }
}
if (_ROOM_A || _ROOM_B1)
{
    if (is_undefined(dm_tile_file) || dm_tile_file == -1)
    {
        show_debug_message("!!! WARNING: No tile data could be found for " + rm_name);
        room_goto_(rmA_ACTION, rm_get_wh("_WestA_00", 0), rm_get_wh("_WestA_00", 1));
        exit;
    }
    else
    {
        ds_map_set(dm_tile_file, "_Tile_File_Name", get_scene_tile_file_name(rm_name, file_data_quest_num));
    }
}
if (_ROOM_A || _ROOM_B1)
{
    room_width = val(ds_map_find_value(dm_tile_file, "width"), 32);
    room_height = val(ds_map_find_value(dm_tile_file, "height"), 32);
    room_width = room_width << 3;
    room_height = room_height << 3;
    room_width = (room_width >> 8) << 8;
    room_height = (room_height >> 8) << 8;
    room_width = max(256, room_width);
    room_height = max(256, room_height);
    rm_w = room_width;
    rm_w_ = rm_w >> 1;
    rm_h = room_height;
    rm_h_ = rm_h >> 1;
    rm_clms = rm_w >> 3;
    rm_rows = rm_h >> 3;
    rm_tile_count = rm_clms * rm_rows;
    rm_clm0 = rm_clms - 32;
    rm_row0 = rm_rows - 32;
    rm_pages_x = rm_w >> 8;
    rm_pages_y = rm_h >> 8;
    view_x_page_min = 0;
    view_x_page_max = rm_pages_x - 1;
    view_y_page_min = 0;
    view_y_page_max = rm_pages_y - 1;
    if (rm_is_bottom_page_locked(_scene_used))
    {
        view_y_page_min = view_y_page_max;
    }
    _datakey = _scene_used + "_FileName" + "_Quest" + hex_str(file_data_quest_num);
    var _FILE_NAME = val(ds_map_find_value(f.dm_rando, _datakey), val(ds_map_find_value(dm_rm, _datakey)));
    db_rm_data_Room_Start(_FILE_NAME, _scene_used);
}
var _PRIO_COUNT, _PRXM_COUNT;
if (_ROOM_A)
{
    var _spawn_permission = 0;
    var _spawn_permission1 = 0;
    var _item_id = undefined;
    var _item_type = undefined;
    var _objver1 = undefined;
    var _objver2 = undefined;
    _PRXM_COUNT = val(ds_map_find_value(dm_spawn, get_spawn_datakey(_scene_used, "_PRXM", -1)));
    _PRIO_COUNT = val(ds_map_find_value(dm_spawn, get_spawn_datakey(_scene_used, "_PRIO", -1)));
}
f.key_count = get_key_count(_DUNGEON_NUM);
f.kakusu_count = get_kakusu_count();
if (room == rmB_NextLife)
{
    if (coming_from == coming_from_FILE || coming_from == coming_from_CONT || coming_from == coming_from_DEAD)
    {
        f.hp = get_stat_max("_Heart");
        f.mp = get_stat_max("_Magic");
        if (coming_from == coming_from_FILE)
        {
            f.xpPending = 0;
        }
        f.xpDrain = 0;
        if (coming_from == coming_from_FILE)
        {
            _i = ds_grid_width(global.OVERWORLD.TreasureMaps_dg) - 1;
            while (_i >= 0)
            {
                ds_grid_set(global.OVERWORLD.TreasureMaps_dg, _i, 5, 0);
                _i--;
            }
        }
        if (coming_from == coming_from_FILE || coming_from == coming_from_CONT)
        {
            if (mod_START_RUN_LIVES)
            {
                lives = STARTING_LIVES + get_life_doll_count();
            }
            else
            {
                lives = STARTING_LIVES;
            }
            f.xpNext = 0;
            if (f.xp)
            {
                var _dl_NEXT = ds_list_create();
                ds_list_add(_dl_NEXT, get_xp_next(0), get_xp_next(1), get_xp_next(2));
                ds_list_sort(_dl_NEXT, 1);
                for (_i = 0; _i < 3; _i++)
                {
                    if (f.xp < ds_list_find_value(_dl_NEXT, _i))
                    {
                        f.xpNext = ds_list_find_value(_dl_NEXT, _i);
                        break;
                    }
                }
                ds_list_destroy(_dl_NEXT);
            }
        }
        global.OVERWORLD.exit_owrc = val(ds_map_find_value(global.OVERWORLD.dm, "_OWRC_North_Palace01"), 32896);
    }
}
if (!f.xpNext)
{
    f.xpNext = min(get_xp_next(0), get_xp_next(1), get_xp_next(2));
}
if (_ROOM_A)
{
    if (coming_from != coming_from_RM_C)
    {
        var _owrc = ds_map_find_value(dm_rm, rm_name + "_OWRC");
        if (!is_undefined(_owrc) && _owrc >= 0)
        {
            global.OVERWORLD.pcrc = _owrc;
            if (DisplayOWPosOnMap_VER || val(ds_map_find_value(dm_rm, rm_name + "_show_ow_pos")))
            {
                global.OVERWORLD.pcrc_map = global.OVERWORLD.pcrc;
            }
        }
    }
}
var _C1 = _ROOM_A && isVal(coming_from, coming_from_FILE, coming_from_CONT);
var _C2 = _ROOM_A && val(ds_map_find_value(f.dm_rando, _rm_name_PREV + "_Dungeon" + "_Area"), _area_name_PREV) != val(ds_map_find_value(f.dm_rando, rm_name + "_Dungeon" + "_Area"), area_name);
var _C3 = coming_from == coming_from_RM_C && (dungeon_num || town_num);
var _C4 = _ROOM_C && (_dungeon_num_PREV || _town_num_PREV);
if (_C1 || _C2 || _C3 || _C4)
{
    ds_map_copy(f.dm_jars, f.dm_jars_DEFAULT);
    spawn_data_set_default();
    with (global.OVERWORLD)
    {
        ds_grid_copy(dg_tsrc, dg_tsrc_def);
        ds_grid_copy(dg_solid, dg_solid_def);
        if (f.items & 8)
        {
            Overworld_tile_change_2a(TileChangeEvent_TYPE_BOOT1);
        }
        _datakey = ds_map_find_first(dm);
        var _LAST = ds_map_find_last(dm);
        while (1)
        {
            if (string_pos("_Open", _datakey) && !string_pos("_Default", _datakey))
            {
                if (!is_undefined(ds_map_find_value(dm, _datakey + "_Default")))
                {
                    ds_map_set(dm, _datakey, ds_map_find_value(dm, _datakey + "_Default"));
                }
            }
            if (_datakey == _LAST)
            {
                break;
            }
            _datakey = ds_map_find_next(dm, _datakey);
        }
        for (_i = 1; _i <= 256; _i++)
        {
            _owrc = val(ds_map_find_value(dm, "_OWRC_River_Devil" + hex_str(_i)));
            if (!is_undefined(ds_map_find_value(dm, hex_str(_owrc) + "_River_Devil" + "_State")))
            {
                ds_map_set(dm, hex_str(_owrc) + "_River_Devil" + "_State", 1);
            }
            else
            {
                break;
            }
        }
        var _owrc = ds_map_find_value(dm, "_RauruPass_OWRC");
        if (!is_undefined(_owrc))
        {
            switch (global.Rando_RauruPass_VER)
            {
                case 1:
                    break;
                case 2:
                    ds_map_set(dm, hex_str(_owrc) + "_River_Devil" + "_State", 0);
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
                    {
                        ds_map_set(dm, hex_str(_owrc) + "_River_Devil" + "_State", 1);
                        ds_grid_set(dg_tsrc, byte(_owrc >> 0), byte(_owrc >> 8), val(ds_map_find_value(dm, "_Rando_River_Devil_TSRC")));
                        ds_grid_set(dg_solid, byte(_owrc >> 0), byte(_owrc >> 8), 1);
                    }
                    break;
                case 3:
                    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
                    {
                        ds_grid_set(dg_tsrc, byte(_owrc >> 0), byte(_owrc >> 8), (TILESET1_TS_IDX << 8) | 213);
                        ds_grid_set(dg_solid, byte(_owrc >> 0), byte(_owrc >> 8), 0);
                    }
                    break;
            }
        }
        if (g.anarkhyaOverworld_MAIN)
        {
            ds_grid_copy(dg_anarkhya_tsrc, dg_anarkhya_tsrc_def);
            ds_grid_copy(dg_anarkhya_tsrc_detail, dg_anarkhya_tsrc_detail_def);
            if (f.items & 8)
            {
                _i = ds_grid_width(dg_anarkhya_tsrc_boots) - 1;
                while (_i >= 0)
                {
                    _owrc = ds_grid_get(dg_anarkhya_tsrc_boots, _i, 0);
                    var _clm = (_owrc >> 0) & 255;
                    var _row = (_owrc >> 8) & 255;
                    ds_grid_set(dg_anarkhya_tsrc, _clm, _row, ds_grid_get(dg_anarkhya_tsrc_boots, _i, 1));
                    _i--;
                }
            }
        }
    }
    if (_DUNGEON_NUM && (_C2 || _C3))
    {
        DungeonMapVisible_refresh(_DUNGEON_NUM);
    }
}
var _datakey = "_Dungeon" + hex_str(_DUNGEON_NUM) + "_Map";
PAUSE_MENU.dungeon_clms = val(ds_map_find_value(dm_rm, _datakey + "_Clm" + "_Count"));
PAUSE_MENU.dungeon_rows = val(ds_map_find_value(dm_rm, _datakey + "_Row" + "_Count"));
if (_ROOM_C)
{
    with (global.OVERWORLD)
    {
        _i = ds_list_size(dl_BoulderCircle_OWRC) - 1;
        while (_i >= 0)
        {
            var _clm = (ds_list_find_value(dl_BoulderCircle_OWRC, _i) >> 0) & 255;
            var _row = (ds_list_find_value(dl_BoulderCircle_OWRC, _i) >> 8) & 255;
            ds_grid_set(dg_tsrc, _clm, _row, ds_grid_get(dg_tsrc_def, _clm, _row));
            ds_grid_set(dg_solid, _clm, _row, ds_grid_get(dg_solid_def, _clm, _row));
            if (g.anarkhyaOverworld_MAIN)
            {
                ds_grid_set(dg_anarkhya_tsrc_detail, _clm, _row, anarkhya_TSRC_BOULDER);
            }
            _i--;
        }
        ds_list_clear(dl_BoulderCircle_broke_order);
        if (val(ds_map_find_value(f.dm_quests, "_Boulder_Circle_Complete")))
        {
            var _clm = (BoulderCircle_center_OWRC >> 0) & 255;
            var _row = (BoulderCircle_center_OWRC >> 8) & 255;
            ds_grid_set(dg_tsrc, _clm, _row, BoulderCircle_center_TSRC);
            ds_grid_set(dg_solid, _clm, _row, 0);
            if (g.anarkhyaOverworld_MAIN)
            {
                ds_grid_set(dg_anarkhya_tsrc, _clm, _row, anarkhya_TSRC_HOLE);
            }
        }
    }
}
if (_ROOM_A || _ROOM_C)
{
    if (!val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
    {
        with (global.OVERWORLD)
        {
            var _RANDO_EXIT_COUNT = val(ds_map_find_value(dm, "_Rando_Exit_Count"));
            for (_i = 1; _i <= _RANDO_EXIT_COUNT; _i++)
            {
                var _owrc = ds_map_find_value(dm, "_Rando_Exit" + hex_str(_i) + "_OWRC");
                if (!is_undefined(_owrc))
                {
                    if (_owrc != val(ds_map_find_value(dm, "_RauruPass_OWRC")))
                    {
                        var _clm = (_owrc >> 0) & 255;
                        var _row = (_owrc >> 8) & 255;
                        ds_grid_set(dg_tsrc, _clm, _row, (TILESET1_TS_IDX << 8) | 16);
                        ds_grid_set(dg_solid, _clm, _row, 1);
                    }
                    ds_map_set(dm, hex_str(_owrc) + "_Open", 0);
                }
            }
        }
    }
}
in_safe_encounter = 0;
if (_ROOM_C || (_ROOM_A && !rm_get_encounter_types(rm_name)))
{
    encounter_type = 0;
}
if (_ROOM_A)
{
    if (encounter_type)
    {
        if (encounter_type & ENC_FARY || is_safe_encounter_rm())
        {
            in_safe_encounter = 1;
        }
    }
    if (coming_from != coming_from_DEAD && encounter_type)
    {
        if (rm_get_encounter_types(rm_name) & encounter_type)
        {
            _i = max(_PRIO_COUNT, _PRXM_COUNT) - 1;
            while (_i >= 0)
            {
                var _spawn_datakey = get_spawn_datakey(rm_name, "_PRIO", _i);
                if (!is_undefined(ds_map_find_value(dm_spawn, _spawn_datakey + "_Spawn_Permission")))
                {
                    ds_map_set(dm_spawn, _spawn_datakey + "_Spawn_Permission", 1);
                }
                _spawn_datakey = get_spawn_datakey(rm_name, "_PRXM", _i);
                if (!is_undefined(ds_map_find_value(dm_spawn, _spawn_datakey + "_Spawn_Permission")))
                {
                    ds_map_set(dm_spawn, _spawn_datakey + "_Spawn_Permission", 1);
                }
                _i--;
            }
        }
        else
        {
            encounter_type = 0;
        }
    }
}
if (_ROOM_A)
{
    global.OVERWORLD.enc_spawn_timer_add = 0;
    if (encounter_type && !in_safe_encounter)
    {
        global.OVERWORLD.enc_spawn_timer_add = 2;
    }
}
if (_ROOM_A)
{
    var _count = ds_list_size(dl_exit_dirs);
    for (_i = 0; _i < _count; _i++)
    {
        for (var _j = 0; _j < 256; _j++)
        {
            var _exit_num = ds_list_find_value(dl_exit_dirs, _i) + _j;
            var _exit_name = rm_name + hex_str(_exit_num);
            if (is_undefined(ds_map_find_value(dm_rm, _exit_name + "_Open")))
            {
                break;
            }
            var _exit = Exit_construct(_exit_name);
            if (_SCENE_IS_RANDOMIZED)
            {
                var _exit_name1 = _scene_used + hex_str(_exit_num);
                with (_exit)
                {
                    ww = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_Width"), 2) << 3;
                    hh = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_Height"), 2) << 3;
                    hh += sign(exit_type & g.EXIT_TYPE_DOOR);
                    ww_ = ww >> 1;
                    hh_ = hh >> 1;
                    image_xscale = ww;
                    image_yscale = hh;
                    xl = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_Exit_x")) << 3;
                    xr = xl + ww;
                    xc = xl + ww_;
                    x = xl;
                    yt = val(ds_map_find_value(g.dm_rm, _exit_name1 + "_Exit_y")) << 3;
                    yb = yt + hh;
                    yc = yt + hh_;
                    y = yt;
                    update_draw_xy();
                    page_x = xl >> 8;
                    if (side & 2)
                    {
                        page_x++;
                    }
                    else if (side & 1)
                    {
                        page_x--;
                    }
                    page_y = yt >> 8;
                    BodyHB_w = ww;
                    BodyHB_h = hh;
                    BodyHB_xl = xl;
                    BodyHB_xr = BodyHB_xl + BodyHB_w;
                    BodyHB_yt = yt;
                    BodyHB_yb = BodyHB_yt + BodyHB_h;
                }
            }
        }
    }
    exit_enter = -4;
    with (Exit)
    {
        if (exitName == f.reen)
        {
            g.exit_enter = id;
            break;
        }
    }
    if (exit_enter == -4)
    {
        show_debug_message("!!! WARNING: No Exit matches f.reen: " + string(f.reen));
        with (Exit)
        {
            g.exit_enter = id;
            break;
        }
        if (exit_enter == -4)
        {
            f.reen = "_WestA_0000";
            var _RM_NAME = get_exit_rm_name(f.reen);
            room_goto_(rmA_ACTION, rm_get_wh(_RM_NAME, 0), rm_get_wh(_RM_NAME, 1));
            exit;
        }
    }
}
if (_ROOM_C)
{
    spells_active = 0;
    if (mod_PC_CUCCO_1 && CuccoSpell2_Acquired && CuccoSpell2_Active && CuccoSpell2_Option)
    {
        spells_active |= 8;
    }
}
else if (_ROOM_A)
{
    if (coming_from != coming_from_RM_A || rm_name != _rm_name_PREV)
    {
        ds_list_clear(dl_spell_history);
        ds_list_add(dl_spell_history, 0);
        spell_cast_this_frame = 0;
        spells_active = 0;
        if (mod_PC_CUCCO_1 && CuccoSpell2_Acquired && CuccoSpell2_Active && CuccoSpell2_Option)
        {
            spells_active |= 8;
        }
        if (!mod_CAST_SPELL_CONDITION && f.spells & spell_selected)
        {
            spell_ready = spell_selected;
        }
    }
}
if (_ROOM_A)
{
    rm_ow_dir = val(ds_map_find_value(dm_rm, rm_name + "_ow_axis"));
    rm_ow_dir &= 3;
    EnterRoom_SpawnGO_timer = EnterRoom_SpawnGO_DELAY;
    g_Room_Start_1(_SCENE_IS_RANDOMIZED, _scene_used);
}
if (_ROOM_A)
{
    var _x = global.pc.x;
    var _y = global.pc.y;
    set_pc_spawn_xy();
    set_xy(global.pc, global.pc.spawn_xl + (sprite_get_width(spr_Placement_16x32) >> 1), global.pc.spawn_yt + (sprite_get_height(spr_Placement_16x32) >> 1));
    update_explored_data();
    set_xy(global.pc, _x, _y);
}
if (_ROOM_A)
{
    g_Room_Start_2(_SCENE_IS_RANDOMIZED, _scene_used);
}
if (_ROOM_A || _ROOM_B1)
{
    if (_ROOM_A)
    {
        with (global.pc)
        {
            set_xy(id, spawn_xl + (sprite_get_width(spr_Placement_16x32) >> 1), spawn_yt + (sprite_get_height(spr_Placement_16x32) >> 1));
            update_view_og();
            rm_set_cam_1a(x, y);
        }
    }
    var _LOCK = clamp(val(ds_map_find_value(dm_rm, _scene_used + "_View" + "_Data")), 0, 3);
    if (_LOCK & 1 || viewH() > rm_h)
    {
        set_camera_xy(viewXL(), rm_h - VIEW_PAD_YB - viewH());
        view_lock_rm |= 12;
        view_lock |= view_lock_rm;
        view_y_page_min = view_y_page_max;
    }
    if (_LOCK & 2 || viewW() > rm_w || rm_pages_x == 2)
    {
        set_camera_xy(rm_w_ - viewW_(), viewYT());
        view_lock_rm |= 3;
        view_lock |= view_lock_rm;
    }
}
if (_ROOM_A)
{
    scene_enter_add_tiles();
}
if (_ROOM_A && global.pc.Disguise_enabled)
{
    _i = ds_list_size(g.dl_TILE_DEPTH_NAMES) - 1;
    while (_i >= 0)
    {
        _val = ds_map_find_value(g.dm_tile_file, ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i) + "_Depth" + "_Layer" + "_Name");
        if (!is_undefined(_val) && is_string(_val))
        {
            if (string_pos("BREAK_", _val) || string_pos("BURNABLE", _val))
            {
                global.pc.Disguise_enabled = 0;
                break;
            }
        }
        _i--;
    }
}
if (_ROOM_A)
{
    instance_create(viewXC() - viewW_(), viewYT(), HUD);
    with (global.pc)
    {
        PC_Room_Start();
    }
    with (go_mgr)
    {
        GameObjectMgr_Room_Start();
    }
    NIAO_Room_Start();
    if (!is_undefined(town_name))
    {
        with (Exit)
        {
            if (open && exitName == val(ds_map_find_value(g.dm_rm, g.town_name + "_FastTravel" + "_Exit" + "A")) && !is_undefined(ds_map_find_value(g.dm_rm, goToExitName + "_FastTravel" + "_Exit" + "_Datakey")))
            {
                var _pi;
                switch (g.town_name)
                {
                    default:
                        _pi = global.PI_BGR3;
                        break;
                    case "_Rauru":
                        _pi = global.PI_BGR4;
                        break;
                    case "_Ruto":
                        _pi = global.PI_BGR4;
                        break;
                    case "_Saria":
                        _pi = global.PI_BGR2;
                        break;
                    case "_Mido":
                        _pi = global.PI_BGR3;
                        break;
                    case "_Nabooru":
                        _pi = global.PI_BGR4;
                        break;
                    case "_Darunia":
                        _pi = global.PI_BGR1;
                        break;
                    case "_New_Kasuto":
                        _pi = global.PI_BGR4;
                        break;
                    case "_Old_Kasuto":
                        _pi = global.PI_BGR3;
                        break;
                    case "_Bulblin":
                        _pi = global.PI_BGR3;
                        break;
                }
                with (GameObject_create(xl - 12, yt - 4, 219, 3, -1, _pi))
                {
                    Torch_ignite();
                }
                break;
            }
        }
    }
}
if (_ROOM_A && _SCENE_IS_RANDOMIZED)
{
    var _normal_room_is_outside = 0;
    var _count1 = ds_list_size(g.dl_niao);
    for (_i = 0; _i < _count1; _i++)
    {
        var _dk = rm_name + "_NIAO" + string(_i);
        var _data = ds_map_find_value(dm_rm, _dk + "_xy");
        var _ver = ds_map_find_value(dm_rm, _dk + "_version");
        _init = ds_map_find_value(dm_rm, _dk + "_init");
        if (!is_undefined(_init))
        {
            if (string_pos("Cloud", script_get_name(_init)) || string_pos("Star", script_get_name(_init)))
            {
                _normal_room_is_outside = 1;
                break;
            }
        }
    }
    if (_normal_room_is_outside)
    {
        var _xl1 = room_width;
        var _yt1 = room_height;
        var _xl2 = room_width;
        var _yt2 = room_height;
        var _exit_sides = 0;
        with (Exit)
        {
            if (side & 3)
            {
                if (side & 1)
                {
                    _xl1 = val(ds_map_find_value(g.dm_rm, exitName + "_Spawn_x")) << 3;
                    _yt1 = val(ds_map_find_value(g.dm_rm, exitName + "_Spawn_y")) << 3;
                }
                else
                {
                    _xl2 = val(ds_map_find_value(g.dm_rm, exitName + "_Spawn_x")) << 3;
                    _yt2 = val(ds_map_find_value(g.dm_rm, exitName + "_Spawn_y")) << 3;
                }
                _exit_sides |= (side & 15);
            }
        }
        var _BG_depth = undefined;
        var _FG_depth = undefined;
        _count1 = ds_list_size(g.dl_TILE_DEPTH_NAMES);
        for (_i = 0; _i < _count1; _i++)
        {
            var _dk = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _i);
            var _depth = ds_map_find_value(g.dm_TILE_DEPTH, _dk);
            var _layer_name = ds_map_find_value(g.dm_tile_file, _dk + "_Depth" + "_Layer" + "_Name");
            if (!is_undefined(_depth) && !is_undefined(_layer_name))
            {
                if (string_pos("BGWALL01", _layer_name))
                {
                    _BG_depth = _depth;
                }
                else
                {
                }
            }
        }
        if (!is_undefined(_BG_depth))
        {
            tile_layer_delete(_BG_depth);
        }
        if (0 && !(_exit_sides & 8) && (_exit_sides & 3) == 3)
        {
            _count1 = ds_list_size(dl_ceiling_bottom_rc);
            for (_i = 0; _i < _count1; _i++)
            {
                var _tile_id = ds_list_find_value(dl_ceiling_bottom_rc, _i);
                if (tile_exists(_tile_id))
                {
                    var _depth = tile_get_depth(_tile_id);
                    var _x = tile_get_x(_tile_id);
                    var _y = tile_get_y(_tile_id);
                    var _clm = _x >> 3;
                    var _row = _y >> 3;
                    for (var _j = 0; _j < global.dg_solid_h; _j++)
                    {
                        _x = _clm << 3;
                        _y = _row << 3;
                        _tile_id = tile_layer_find(_depth, _x, _y);
                        if (_tile_id != -1)
                        {
                            if (tile_get_top(_tile_id) < 128)
                            {
                                tile_delete_(_tile_id);
                                tile_change_1a(_depth, _x, _y, 0, 0, 0, 0, 0);
                            }
                        }
                        else
                        {
                            break;
                        }
                        _row--;
                        if (_row < 0)
                        {
                            break;
                        }
                    }
                }
            }
        }
    }
}
if (_ROOM_A || _ROOM_C)
{
    cutscene = 0;
    cutscene_house_built = 0;
    var _DATAKEY = rm_name + "_CutScene";
    var _count = val(ds_map_find_value(dm_spawn, _DATAKEY + "_Count"));
    for (_i = 1; _i <= _count; _i++)
    {
        _datakey = _DATAKEY + hex_str(_i);
        var _obj = val(ds_map_find_value(dm_spawn, _datakey + "_Object"));
        if (_obj)
        {
            var _ver = val(ds_map_find_value(dm_spawn, _datakey + "_Version"));
            var _xl = val(ds_map_find_value(dm_spawn, _datakey + "_x"));
            var _yt = val(ds_map_find_value(dm_spawn, _datakey + "_y"));
            var _pi = val(ds_map_find_value(dm_spawn, _datakey + "_Palette" + "_Idx"));
            GameObject_create(_xl, _yt, _obj, _ver, _datakey, _pi);
        }
    }
}
if (_ROOM_A)
{
    var _count2 = 1;
    var _spawn_datakey2 = g.rm_name + "_Challenge" + hex_str(_count2++);
    var _obj2 = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_obj_idx");
    while (!is_undefined(_obj2))
    {
        var _ver = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_version");
        var _xl = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_x");
        var _yt = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_y");
        var _spawn_datakey = _spawn_datakey2;
        var _obj = _obj2;
        with (GameObject_create(_xl, _yt, _obj, _ver, _spawn_datakey))
        {
        }
        _spawn_datakey2 = g.rm_name + "_Challenge" + hex_str(_count2++);
        _obj2 = ds_map_find_value(g.dm_spawn, _spawn_datakey2 + "_obj_idx");
    }
}
if (_ROOM_B1)
{
    counter1 = 0;
    pc_lock = 0;
    cutscene = 0;
    game_end_state = 0;
    f.reen = "_WestA_0000";
    ds_map_clear(dm_room_history);
    CuccoSpell2_Option = 1;
    CuccoSpell2_Acquired = 0;
    CuccoSpell2_Active = 0;
    if (!instance_exists(TitleScreen))
    {
        instance_create(0, 0, TitleScreen);
    }
    with (TitleScreen)
    {
        x = HOME_X;
        y = HOME_Y;
        counter = 256;
        cycle_num = 0;
        story_y = TITLE_Y_START + STORY_YOFF;
        title_y = -(story_y + Story_H);
        sstar_can_draw = 1;
        sstar_is_first_cycle = 1;
        sstar_moveNum = 0;
        cover_can_draw = 1;
    }
}
if (_ROOM_A)
{
    if (global.RandoHints_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
    {
        var _count = val(ds_map_find_value(f.dm_rando, "_Rando_Hint_Count"));
        for (_i = 1; _i <= _count; _i++)
        {
            var _item_id = ds_map_find_value(f.dm_rando, "_Rando_Hint" + hex_str(_i) + "_Item");
            if (!is_undefined(_item_id))
            {
                if (ds_list_find_index(dl_Spell_STR, _item_id) != -1)
                {
                    _val = val(ds_map_find_value(dm_Spell, "_Bit" + _item_id));
                    ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_i) + "_Item" + "_Found", f.spells & _val);
                }
                else
                {
                    ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_i) + "_Item" + "_Found", item_acquired(_item_id));
                }
            }
        }
    }
}
