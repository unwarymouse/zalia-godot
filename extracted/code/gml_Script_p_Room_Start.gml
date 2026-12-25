show_debug_message("p_Room_Start()");
var _scene_used = g.rm_name;
if (global.SceneRando_enabled)
{
    _scene_used = val(ds_map_find_value(f.dm_rando, "_SceneRando_Scene_Randomized" + g.rm_name), _scene_used);
}
ds_map_set(global.FallScene_dm, "_Counter", 1);
ds_map_set(global.FallScene_dm, "_PI_Sequence_Index", 0);
ds_map_set(global.FallScene_dm, "_Current_Fall_Speed", val(ds_map_find_value(global.FallScene_dm, "_Fall_Speed_Default"), 2));
ds_map_set(global.FallScene_dm, "_Current_y", fall_scene_get_y_base());
Flash_Pal_timer = 0;
Flash_Bgr_timer = 0;
SpellFlash_PC_timer = 0;
SpellFlash_GOB_timer = 0;
SpellReady_flash_timer = 0;
if (room != rmB_Death)
{
    global.BackgroundColor_at_death = -1;
}
if (g.room_type == "A")
{
    global.BackgroundColor_scene = val(ds_map_find_value(g.dm_rm, g.rm_name + "_BackgroundColor"), C_BLK1);
}
else if (room == rmB_GameOver)
{
    global.BackgroundColor_scene = GameOverScreen_BGR_COLOR;
}
else
{
    global.BackgroundColor_scene = C_BLK1;
}
if (g.room_type == "A" && global.BackgroundColor_scene != C_BLK1)
{
    var _qualifies = global.Halloween1_enabled;
    if (!_qualifies && g.view_y_page_min == g.view_y_page_max && g.RandoPalette_state)
    {
        if (global.BackgroundColor_scene == C_VLT2 || global.BackgroundColor_scene == C_BLU2 || global.BackgroundColor_scene == C_BLU4 || global.BackgroundColor_scene == C_PUR3)
        {
            _qualifies = !irandom(15);
        }
    }
    if (_qualifies)
    {
        var _INST = NIAO_create2(0, 0, 3, 1336);
        if (_INST != -4)
        {
            global.BackgroundColor_scene = C_BLK1;
        }
    }
}
if (global.SceneRando_enabled)
{
    if (_scene_used != g.rm_name)
    {
        var _color = val(ds_map_find_value(g.dm_rm, _scene_used + "_BackgroundColor"), global.BackgroundColor_scene);
        if (_color == C_BLK1)
        {
            global.BackgroundColor_scene = C_BLK1;
        }
    }
}
set_background_color(global.BackgroundColor_scene);
pal_rm_def = undefined;
pal_rm_new = "";
pal_rm_curr = "";
pal_rm_file = undefined;
pal_rm_dark = pal_rm_dark_DEFAULT;
var _FILE_CLEANING = g.FileCleaning01_STATE && g.room_type == "A" && g.rm_name == g.FileCleaning01_rm_name;
var _dm_pal_data_datakey = g.rm_name;
switch (g.room_type)
{
    case "A":
        if (_FILE_CLEANING)
        {
            if (!is_undefined(g.dm_tile_file))
            {
                var _val = json_encode(g.dm_tile_file);
                pal_rm_file = get_palette_via_file_data(_val);
            }
        }
        else
        {
            var _dk = _scene_used + "_FileName" + "_Quest" + hex_str(g.file_data_quest_num);
            _dk = ds_map_find_value(g.dm_rm, _dk);
            if (!is_undefined(_dk))
            {
                pal_rm_file = ds_map_find_value(dm_scene_palette, _dk + "_BGR");
            }
            if (is_undefined(pal_rm_file))
            {
                pal_rm_file = get_palette_via_file_data(0, g.rm_name, g.file_data_quest_num);
            }
        }
        break;
    case "B":
        if (room == rmB_Title)
        {
            var _dk = "Title_000";
            pal_rm_file = ds_map_find_value(dm_scene_palette, _dk + "_BGR");
            if (is_undefined(pal_rm_file) || _FILE_CLEANING)
            {
                var _val;
                if (_FILE_CLEANING)
                {
                    _val = json_encode(g.dm_tile_file);
                }
                else
                {
                    _val = 0;
                }
                pal_rm_file = get_palette_via_file_data(_val, _dk, g.file_data_quest_num);
            }
        }
        else
        {
            _dm_pal_data_datakey = room_get_name(room);
        }
        break;
    case "C":
        pal_rm_def = OW_PAL;
        break;
}
if (is_undefined(pal_rm_def))
{
    if (!is_undefined(pal_rm_file))
    {
        pal_rm_def = PAL_SET2;
        _count1 = val(ds_map_find_value(global.dm_pi, "BGR_Count")) * global.PAL_CHAR_PER_PAL;
        pal_rm_def += string_copy(pal_rm_file, 1, _count1);
        var _val1 = ds_map_find_value(dm_scene_palette, _scene_used + "_MOB");
        if (!is_undefined(_val1))
        {
            pal_rm_def += _val1;
        }
        else if (g.area_name == "_TownA_")
        {
            pal_rm_def += PAL_NPC_SET1;
        }
        else if (g.area_name == "_TownB_")
        {
            pal_rm_def += PAL_NPC_SET2;
        }
        else if (g.dungeon_num)
        {
            pal_rm_def += PAL_MOB_SET2;
        }
        else
        {
            pal_rm_def += PAL_MOB_SET1;
        }
        pal_rm_def += pal_rm_dark;
    }
    else
    {
        pal_rm_def = val(ds_map_find_value(dm_pal_data, _dm_pal_data_datakey), pal_rm_DEFAULT);
        pal_rm_def += pal_rm_dark;
    }
}
p_Room_Start_palette_rando();
if (room != rmB_Title && room != rmB_FileSelect)
{
    var _idx = val(ds_map_find_value(global.pc.dm_skins, "_Current_Idx"));
    var _pal = get_pc_skin_palette(_idx);
    pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_PC1), string_length(_pal), _pal);
}
pal_rm_dark_idx = val(ds_map_find_value(g.dm_rm, g.rm_name + "_DarkRoom"), -1);
pal_rm_dark_idx = clamp(pal_rm_dark_idx, -1, ds_grid_width(dg_pal_rm_dark) - 1);
if (!is_undefined(pal_rm_def) && pal_rm_dark_idx + 1 && g.rm_brightness < g.RM_BRIGHTNESS_MAX)
{
    var _idx = clamp(g.rm_brightness, 0, ds_grid_height(dg_pal_rm_dark) - 1);
    pal_rm_dark = ds_grid_get(dg_pal_rm_dark, pal_rm_dark_idx, _idx);
    pal_rm_def = string_copy(pal_rm_def, 1, global.PAL_CHAR_PER_SET);
    pal_rm_def += pal_rm_dark;
}
var _LEN1 = string_length(pal_rm_def);
if (_LEN1 < global.PAL_CHAR_PER_SCENE)
{
    pal_rm_def += string_repeat("0", global.PAL_CHAR_PER_SCENE - _LEN1);
}
else
{
    pal_rm_def = string_copy(pal_rm_def, 1, global.PAL_CHAR_PER_SCENE);
}
if (global.Halloween1_enabled && g.room_type == "A")
{
    if (g.town_name == "_Rauru" || g.town_name == "_Ruto" || g.town_name == "_Saria" || g.town_name == "_Mido" || g.town_name == "_Nabooru" || g.town_name == "_Darunia" || g.town_name == "_New_Kasuto" || g.town_name == "_Old_Kasuto")
    {
        var _pal = 0;
        var _mob_pal = build_pal(C_VLT1, C_VLT2, C_YLW4, C_BLK1, -2, -2, -2, -2);
        _mob_pal += build_pal(C_VLT1, C_ORG3, C_BLK1, C_BLK1, -2, -2, -2, -2);
        _mob_pal += build_pal(C_RED3, C_ORG4, C_BLK1, C_BLK1, -2, -2, -2, -2);
        _mob_pal += build_pal(C_VLT1, C_PNK3, C_BLK1, C_BLK1, -2, -2, -2, -2);
        if (val(ds_map_find_value(g.dm_rm, g.rm_name + "_Town" + "_House")))
        {
            _pal = build_pal(C_BLU4, C_VLT4, C_BLK1, C_BLK1, -2, -2, -2, -2);
            _pal += build_pal(C_VLT3, C_BLK1, C_BLK1, C_BLK1, -2, -2, -2, -2);
            _pal += build_pal(C_BLU3, C_MGN4, C_YLW4, C_BLK1, -2, -2, -2, -2);
            _pal += build_pal(C_YLW1, C_YGR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
        }
        else if (val(ds_map_find_value(g.dm_rm, g.rm_name + "_Town" + "_Outside")))
        {
            switch (g.town_name)
            {
                default:
                    _pal = 0;
                    _mob_pal = 0;
                    break;
                case "_Rauru":
                    _pal = build_pal(C_ORG1, C_YLW3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_PUR3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_BLK1, C_ORG3, C_YLW4, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_BLU2, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Ruto":
                    _pal = build_pal(C_ORG4, C_BLK1, C_GRY4, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRY2, C_YLW3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRY2, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_VLT4, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Saria":
                    _pal = build_pal(C_GRY3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_CYN3, C_VLT4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRY2, C_CYN4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_RED2, C_RED4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Mido":
                    _pal = build_pal(C_YLW3, C_YLW4, C_PUR2, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRN1, C_GRN3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_YLW4, C_GRN3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_VLT4, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Nabooru":
                    _pal = build_pal(C_ORG1, C_YLW3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_PUR3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRN3, C_YGR4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_BLU2, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Darunia":
                    _pal = build_pal(C_YLW3, C_PUR4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_VLT2, C_CYN4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_ORG1, C_ORG3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_PNK3, C_YLW4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_New_Kasuto":
                    _pal = build_pal(C_ORG3, C_ORG4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_YLW3, C_YLW4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRY3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_BLU2, C_PUR3, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    break;
                case "_Old_Kasuto":
                    _pal = build_pal(C_GRY3, C_GRY4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_CYN3, C_VLT4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_GRY2, C_CYN4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _pal += build_pal(C_RED2, C_RED4, C_BLK1, C_BLK1, -2, -2, -2, -2);
                    _mob_pal = 0;
                    break;
            }
        }
        else
        {
            _mob_pal = 0;
        }
        if (_pal != 0)
        {
            pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_BGR1), string_length(_pal), _pal);
        }
        if (_mob_pal != 0)
        {
            pal_rm_def = strReplaceAt(pal_rm_def, get_pal_pos(global.PI_MOB_ORG), string_length(_mob_pal), _mob_pal);
        }
    }
}
with (g.burnable_mgr)
{
    if (scene_has_burnable)
    {
        other.pal_rm_def = strReplaceAt(other.pal_rm_def, get_pal_pos(Burnable_pi), string_length(Burnable_PAL), Burnable_PAL);
    }
}
switch (room)
{
    case rmB_Title:
        break;
    case rmB_FileSelect:
        break;
    case rmB_NextLife:
        break;
    case rmB_Death:
        break;
    case rmB_GameOver:
        var _pal = build_pal(C_WHT1, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
        pal_rm_def = strReplaceAt(pal_rm_def, PAL_POS_MOB2, string_length(_pal), _pal);
        break;
    case rmB_ContinueSave:
        var _pal = build_pal(C_RED2, C_RED3, C_BLK1, C_BLK1, -2, -2, -2, -2);
        pal_rm_def = strReplaceAt(pal_rm_def, PAL_POS_BGR1, string_length(_pal), _pal);
        break;
}
var _i = val(ds_map_find_value(global.FallScene_dm, "_Type_Count")) - 1;
while (_i >= 0)
{
    var _type_ = string(_i + 1);
    var _count = val(ds_map_find_value(global.FallScene_dm, _type_ + "_PI" + "_Count"));
    for (var _j = 0; _j < _count; _j++)
    {
        var _num_ = hex_str(_j + 1);
        var _dk = _type_ + "_PI" + _num_;
        var _color_order = val(ds_map_find_value(global.FallScene_dm, _dk + "_Color" + "_Order"), global.PAL_BASE_COLOR_ORDER);
        var _parent = val(ds_map_find_value(global.FallScene_dm, _dk + "_Parent"), global.PI_BGR1);
        var _name = val(ds_map_find_value(global.FallScene_dm, _dk + "_Name"), _dk);
        ds_map_set(global.FallScene_dm, _dk, add_pi_permut(_parent, _color_order, _name));
    }
    _i--;
}
global.spell_unaffordable_pi = add_pi_permut(global.PI_GUI1, "BWRGKYMC", "spell unaffordable");
global.spell_futile_pi = add_pi_permut(global.PI_GUI1, "RBWGMKYC", "spell futile");
var _count1 = val(ds_map_find_value(global.dm_pi, "BGR_Count"));
for (_i = 0; _i < _count1; _i++)
{
    var _pi = val(ds_map_find_value(global.dm_pi, "BGR" + string(_i + 1) + "_Palette" + "_Index"));
    for (var _j = 4; _j < global.COLORS_PER_PALETTE; _j++)
    {
        var _color = get_pal_color(pal_rm_def, _pi, string_char_at(global.PAL_BASE_COLOR_ORDER, _j + 1));
        if (_color == ds_list_find_value(dl_BASE_COLORS, _j))
        {
            var _pos = get_pal_pos(_pi);
            _pos += (global.PAL_CHAR_PER_COLOR * _j);
            _color = get_pal_color(pal_rm_def, _pi, string_char_at(global.PAL_BASE_COLOR_ORDER, (_j - 4) + 1));
            pal_rm_def = strReplaceAt(pal_rm_def, _pos, global.PAL_CHAR_PER_COLOR, color_str(_color));
        }
    }
}
pal_rm_def = change_pal(pal_rm_def);
pal_rm_def = string_copy(pal_rm_def, 1, global.PAL_CHAR_PER_SCENE);
