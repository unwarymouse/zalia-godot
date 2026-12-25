var _FILE_NAME = "UserPreferences.txt";
if (!file_exists(_FILE_NAME))
{
    save_game_pref();
}
var _FILE = file_text_open_read(working_directory + _FILE_NAME);
var _ENCODED = file_text_read_string(_FILE);
file_text_close(_FILE);
var _dm_FILE_DATA = json_decode(_ENCODED);
if (_dm_FILE_DATA == -1)
{
    show_debug_message("");
    show_debug_message("!!!! WARNING! load_game_pref(). `_dm_file_data` failed to get data from '" + _FILE_NAME + "' !!!!");
    show_debug_message("");
    exit;
}
g.WindowScale_scale = val(ds_map_find_value(_dm_FILE_DATA, "_Window_Scale"), g.WindowScale_scale);
window_set_scale(window_get_scale());
var _XL = g.window_center_x - ((viewW() * g.WindowScale_scale) >> 1);
var _YT = g.window_center_y - ((viewH() * g.WindowScale_scale) >> 1);
window_set_position_(_XL, _YT);
window_set_fullscreen(val(ds_map_find_value(_dm_FILE_DATA, "_Fullscreen")));
var _val = ds_map_find_value(_dm_FILE_DATA, f.SDNAME_volume_sound);
if (!is_undefined(_val))
{
    Audio.snd_vol = _val;
    audio_group_set_gain(2, Audio.snd_vol / 10, 0);
}
_val = ds_map_find_value(_dm_FILE_DATA, f.SDNAME_volume_music);
if (!is_undefined(_val))
{
    Audio.mus_vol = _val;
    audio_group_set_gain(1, Audio.mus_vol / 10, 0);
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Music_Set");
if (!is_undefined(_val))
{
    Audio.audio_set = string(_val);
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Audio_Random_Custom");
if (!is_undefined(_val))
{
    Audio.dm_random_custom = json_decode(_val);
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Input_Preferences");
if (!is_undefined(_val))
{
    var _dm = json_decode(_val);
    ds_map_copy(Input.dm_UserInputConfig, _dm);
    ds_map_destroy(_dm);
    _dm = undefined;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Background_Flashing");
if (!is_undefined(_val))
{
    p.BackgroundFlash_setting = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Screen_Shake");
if (!is_undefined(_val))
{
    g.ScreenShake_user_pref = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Dialogue_Speed");
if (!is_undefined(_val))
{
    g.mod_DLG_SPEED = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Game_Font");
if (!is_undefined(_val))
{
    global.game_font_idx = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Indicate_Spell_Active");
if (!is_undefined(_val))
{
    g.mod_IndicateSpellActive = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Torch_Lighting");
if (!is_undefined(_val))
{
    g.torch_lighting_method = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_HUD_Type");
if (!is_undefined(_val))
{
    global.HUD_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Quest_Timer_Show");
if (!is_undefined(_val))
{
    global.QuestTimer_show = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Frenzy_Stab");
if (!is_undefined(_val))
{
    g.mod_StabFrenzy = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Cucco_Spell02_Preference");
if (!is_undefined(_val))
{
    g.CuccoSpell2_Option = _val > 0;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Palette");
if (!is_undefined(_val))
{
    g.RandoPalette_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Enemy");
if (!is_undefined(_val))
{
    global.EnemyRando_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Overworld_TSRC");
if (!is_undefined(_val))
{
    global.can_rando_ow_tsrc = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Scene");
if (!is_undefined(_val))
{
    global.SceneRando_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Hint");
if (!is_undefined(_val))
{
    global.RandoHints_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Rando_Dungeon_Tileset_");
if (!is_undefined(_val))
{
    global.RandoDungeonTilesets_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Halloween01");
if (!is_undefined(_val))
{
    global.Halloween1_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Map_Show_Key");
if (!is_undefined(_val))
{
    g.RandoKeys_MAP_items_show_keys = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Overworld_Mark_Acquired");
if (!is_undefined(_val))
{
    global.MarkItemLocations_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Overworld_Mark_Hidden_Exit");
if (!is_undefined(_val))
{
    g.HiddenExitIndicator_enabled = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_PC_Sprite_Set");
if (!is_undefined(_val))
{
    ds_map_set(global.pc.dm_skins, "_Current_Idx", clamp(_val, 0, val(ds_map_find_value(global.pc.dm_skins, "_Set_Count")) - 1));
}
_val = ds_map_find_value(_dm_FILE_DATA, "_DevTools_State");
if (!is_undefined(_val))
{
    g.DevTools_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_DoubleJump_State");
if (!is_undefined(_val))
{
    g.DoubleJump_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_DevDash_State");
if (!is_undefined(_val))
{
    g.DevDash_state = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Debug_Overlay_State");
if (!is_undefined(_val))
{
    g.can_show_debug_overlay = _val;
    show_debug_overlay(g.can_show_debug_overlay);
}
_val = ds_map_find_value(_dm_FILE_DATA, "_All_BGR_Black_State");
if (!is_undefined(_val))
{
    g.all_bg_black_only = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Frame_Count_App_can_draw");
if (!is_undefined(_val))
{
    global.App_frame_count_can_draw = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Frame_Count_App_Unpaused_can_draw");
if (!is_undefined(_val))
{
    global.App_frame_count_unpaused_can_draw = _val;
}
_val = ds_map_find_value(_dm_FILE_DATA, "_Frame_Count_Room_can_draw");
if (!is_undefined(_val))
{
    global.Room_frame_count_can_draw = _val;
}
ds_map_destroy(_dm_FILE_DATA);
_dm_FILE_DATA = undefined;
