show_debug_message("g_Room_End()");
var _exists = 0;
if (room_type == "A")
{
    GOB_rm_end_clean_up_1();
}
if (!area_is_ow(f.reen))
{
    counter1 = 0;
}
pc_lock = 0;
global.pc.state = global.pc.state_NULL;
gui_window_can_draw = 0;
gui_state = gui_state_NONE;
menu_state = 0;
menu_built_count = 0;
level_up_timer = 0;
dialogue_source = -4;
with (PAUSE_MENU)
{
    canDrawSections = 0;
    canDrawItems = 0;
    canDrawSpells = 0;
}
with (LEVEL_MENU)
{
    canDrawSections = 0;
    cnt_draw_rows = 0;
}
with (DIALOGUE_WINDOW)
{
    dialogue = dialogue_DEF;
    dlg_line_cnt = 0;
    writ_char_pos = 0;
    writ_line_idx = 0;
    writ_line_char_pos = 0;
    writ_dlg = "";
    cnt_draw_rows = 0;
}
with (global.OPTIONS_MENU)
{
    cnt_draw_rows = 0;
}
with (QUIT_APP_MENU)
{
    cnt_draw_rows = 0;
    cursor_option = 0;
}
if (!is_undefined(exit_leave) && instance_exists(exit_leave))
{
    instance_destroy(exit_leave);
}
exit_leave = -4;
exit_leave_pending = -4;
NIAO_Room_End();
_exists = variable_instance_exists(id, "dm_tile_file");
if (_exists)
{
    _exists = !is_undefined(dm_tile_file);
}
if (_exists)
{
    _exists = ds_exists(dm_tile_file, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_tile_file);
}
if (_exists)
{
    dm_tile_file = undefined;
}
ds_map_clear(dm_hidden_tiles);
ds_list_clear(dl_hidden_tiles);
show_debug_message("########################################################################");
repeat (8)
{
    show_debug_message("");
}
