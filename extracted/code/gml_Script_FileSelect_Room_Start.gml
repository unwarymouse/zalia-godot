if (!persistent || room != rmB_FileSelect)
{
    exit;
}
show_debug_message("FileSelect_Room_Start()");
state = State_NULL;
state_pending = State_MAIN;
state_previous = state;
fairy_x = FAIRY_X1;
fairy_y = FAIRY_Y1;
sprites_fairy_idx = 0;
MenuCursor_sprite = ds_list_find_value(dl_sprites_fairy, sprites_fairy_idx);
MenuCursor_x = 0;
MenuCursor_y = 0;
doll_x = DOLL_X1;
doll_y = DOLL_Y1;
saveNameX = SAVE_NAME_X1;
saveNameY = SAVE_NAME_Y1;
Main_cursor = 0;
Register_cursor = 0;
Eliminate_cursor = 0;
input_start_pressed = 0;
input_select_pressed = 0;
input_select_held = 0;
input_a_pressed = 0;
input_b_pressed = 0;
input_right_pressed = 0;
input_right_held = 0;
input_left_pressed = 0;
input_left_held = 0;
input_down_pressed = 0;
input_down_held = 0;
input_up_pressed = 0;
input_up_held = 0;
InputConfirm_pressed = 0;
InputBack_pressed = 0;
Register_file_num = 1;
REGISTER_rando_is_on = 0;
REGISTER_file_seed = 0;
REGISTER_new_save_file_name = 0;
ds_list_clear(dl_save_file_registered);
for (var _i = 0; _i < 3; _i++)
{
    var _val = get_saved_value(_i + 1, f.SDNAME_saveCreated, 0);
    ds_list_add(dl_save_file_registered, _val);
}
FS_set_stats();
ds_map_clear(g.dm_RandoHintsRecorder);
var _seed = 0;
ds_map_clear(dm_RandoSeeds);
for (var _file_num = 1; _file_num <= 3; _file_num++)
{
    var _datakey1 = get_file_seed_dk(_file_num, 1);
    var _datakey2 = get_file_seed_dk(_file_num, 2);
    _seed = Rando_get_new_seed();
    if (get_saved_value(_file_num, f.SDNAME_saveCreated, 0))
    {
        _seed = get_saved_value(_file_num, _datakey1, _seed);
        ds_map_set(dm_RandoSeeds, _datakey1, _seed);
        _seed = get_saved_value(_file_num, _datakey2, _seed);
        ds_map_set(dm_RandoSeeds, _datakey2, _seed);
    }
    else
    {
        FileSelect_change_rando_seed(_file_num, _seed);
    }
}
Rando_failed = 0;
RandoState = RandoState_MAIN;
FileSelect_Rando_cursor_reset(RandoState_MAIN);
FileSelect_Rando_cursor_reset(RandoState_ITEM);
Rando_start_spells = 0;
FileSelect_Rando_cursor_reset(RandoState_SPELL);
FileSelect_Rando_cursor_reset(RandoState_DUNGEON);
FileSelect_Rando_cursor_reset(RandoState_ENEMY);
RandoSEED_EDIT_state = 0;
RandoSeedChar_cursor = 0;
FileSelect_Rando_cursor_reset(RandoState_SEED);
FileSelect_Rando_cursor_reset(RandoState_OTHER);
RandoOTHER_ITEMS_cursor = RandoOTHER_ITEMS_cursor_ITEM;
RandoOTHER_ITEMS_item_cursor = RandoOTHER_ITEMS_item_cursor_CANDLE;
RandoOTHER_SPELLS_cursor = RandoOTHER_SPELLS_cursor_PROTECT;
RandoOTHER_SKILLS_cursor = 0;
RandoOTHER_REQUIRE_cursor = RandoOTHER_REQUIRE_cursor_CRYSTALS;
FileSelect_init_rando_settings();
covered = 1;
cue_cover_start = -1;
cue_cover_stop = CUE_COVER_STOP_0A;
cue_change_state = CUE_CHANGE_STATE_0A;
f.quest_num = 1;
g.game_end_state = 0;
g.counter1 = 0;
timer = 255;
if (room == rmB_FileSelect)
{
    timer1 = cue_cover_stop;
}
else
{
    timer1 = 0;
}
cursor_timer1 = 0;
cursor_dir = 0;
CharTable_cursor_char = 0;
save_num_selected = 0;
