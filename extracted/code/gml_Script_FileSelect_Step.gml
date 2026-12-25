if (room_is_type("B"))
{
    FileSelect_udp2();
}
if (room != rmB_FileSelect)
{
    exit;
}
input_start_pressed = Input.Pause_pressed;
input_select_pressed = Input.Magic_pressed;
input_select_held = Input.Magic_held;
input_a_pressed = Input.Jump_pressed;
input_b_pressed = Input.Other1_pressed;
input_right_pressed = Input.Right_pressed;
input_right_held = Input.Right_held;
input_left_pressed = Input.Left_pressed;
input_left_held = Input.Left_held;
input_down_pressed = Input.Down_pressed;
input_down_held = Input.Down_held;
input_up_pressed = Input.Up_pressed;
input_up_held = Input.Up_held;
InputConfirm_pressed = input_a_pressed || input_start_pressed;
InputBack_pressed = input_b_pressed || keyboard_check_pressed(vk_backspace);
if (timer1 > 0)
{
    timer1 -= (1 * global.delta_multiplier);
    if (timer1 <= 0)
    {
        timer1 = 0;
        if (covered)
        {
            covered = 0;
            cue_cover_stop = -1;
            if (state == State_NULL && state_pending == State_MAIN)
            {
                cue_change_state = g.counter1;
            }
        }
    }
}
if (state == State_NULL && g.counter1 == cue_change_state)
{
    state = state_pending;
    REGISTER_new_save_file_name = 0;
    CharTable_cursor_char = 0;
    cue_change_state = -1;
    cursor_timer1 = 0;
    switch (state)
    {
        case State_MAIN:
            Main_cursor = MainOption_COUNT - 1;
            break;
        case State_REGISTER:
            Register_cursor = RegisterOption_COUNT - 1;
            break;
        case State_ELIMINATE:
            Eliminate_cursor = EliminateOption_COUNT - 1;
            break;
    }
    FileSelect_cursor_move(state, 1);
    if (state_previous != State_RANDO && state_pending != State_RANDO)
    {
        for (var _i = 0; _i < 3; _i++)
        {
            ds_list_set(f.dl_save_names, _i, get_saved_value(_i + 1, f.SDNAME_save_name, string_repeat(" ", 8)));
        }
    }
    if (state == State_MAIN)
    {
        FS_set_stats();
    }
    if (state != State_REGISTER && state != State_RANDO)
    {
        ds_map_clear(f.dm_rando);
        FileSelect_init_rando_settings();
    }
    ds_list_clear(dl_save_file_registered);
    for (var _i = 0; _i < 3; _i++)
    {
        ds_list_add(dl_save_file_registered, get_saved_value(_i + 1, f.SDNAME_saveCreated, 0));
    }
    if (state == State_REGISTER)
    {
        FileSelect_clear_save_file_rando_info(Register_file_num);
    }
}
if (state != State_NULL)
{
    timer = (timer + 1) & 255;
}
if (save_num_selected && g.counter1 == CUE_CHANGE_ROOM)
{
    g.game_end_state = 0;
    var _USE_RANDO_SEED;
    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_PBAG_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Skill_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Cost")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Spawner")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_ENIGMA")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_HP")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Damage")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Dungeon_Room")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Dungeon_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Dungeon_Boss")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Town_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Level_Cost")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_XP")))
    {
        _USE_RANDO_SEED = 1;
    }
    else
    {
        _USE_RANDO_SEED = 0;
    }
    var _SEED = 0;
    if (_USE_RANDO_SEED)
    {
        _SEED = FileSelect_get_file_seed(save_num_selected, f.quest_num, _SEED);
    }
    var _datakey = "_Quest_Puzzles_Set";
    if (!val(ds_map_find_value(f.dm_quests, _datakey)))
    {
        if (_USE_RANDO_SEED)
        {
            random_set_seed(_SEED);
        }
        else
        {
            randomize();
        }
        var _count;
        if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Spell_Locations")))
        {
            _count = global.Rando_SpellSequence_SPELL_COUNT;
        }
        else
        {
            _count = 4;
        }
        new_quest_init_puzzles(_count);
        ds_map_set(f.dm_quests, _datakey, 1);
    }
    var _DATAKEY1 = "_Target_Game_Order";
    _datakey = _DATAKEY1 + "_Set";
    if (!val(ds_map_find_value(f.dm_quests, _datakey)))
    {
        ds_map_set(f.dm_quests, _datakey, 1);
        var _dl_order = ds_list_create();
        if (f.quest_num == 1)
        {
            ds_list_add(_dl_order, 2, 6, 9, 9, 10, 11, 11, 4, 5, 8);
        }
        else
        {
            ds_list_add(_dl_order, 4, 4, 5, 5, 8, 8, 8, 3, 7, 13);
        }
        var _COUNT = ds_list_size(_dl_order);
        var _order = "";
        for (var _i = 0; _i < 8; _i++)
        {
            ds_list_shuffle(_dl_order);
            for (var _j = 0; _j < _COUNT; _j++)
            {
                _order += hex_str(ds_list_find_value(_dl_order, _j));
            }
        }
        ds_map_set(f.dm_quests, _DATAKEY1 + "_Reset", _order);
        ds_map_set(f.dm_quests, _DATAKEY1, _order);
        ds_list_destroy(_dl_order);
        _dl_order = undefined;
    }
    random_set_seed(_SEED);
    g.RandomOG_started = 0;
    for (var _i = 0; _i < g.dl_RandomOG_SIZE; _i++)
    {
        ds_list_set(g.dl_RandomOG, _i, 0);
    }
    room_goto_(5);
    exit;
}
if (!covered && g.counter1 == cue_cover_start)
{
    covered = 1;
    cue_cover_start = -1;
}
if (covered && g.counter1 == cue_cover_stop)
{
    covered = 0;
    cue_cover_stop = -1;
    timer1 = 0;
}
if (!covered && state != State_NULL)
{
    switch (state)
    {
        case State_MAIN:
            FileSelect_Main_update();
            break;
        case State_REGISTER:
            FileSelect_Register_update();
            break;
        case State_RANDO:
            switch (RandoState)
            {
                case RandoState_MAIN:
                    FileSelect_RandoStateMAIN_update();
                    break;
                case RandoState_ITEM:
                    FileSelect_RandoStateITEM_update();
                    break;
                case RandoState_SPELL:
                    FileSelect_RandoStateSPELL_update();
                    break;
                case RandoState_DUNGEON:
                    FileSelect_RandoStateDUNGEON_update();
                    break;
                case RandoState_ENEMY:
                    FileSelect_RandoStateENEMY_update();
                    break;
                case RandoState_OTHER:
                    FileSelect_RandoStateOTHER_update();
                    break;
                case RandoState_SEED:
                    FileSelect_RandoStateSEED_update();
                    break;
            }
            break;
        case State_ELIMINATE:
            FileSelect_Eliminate_update();
            break;
    }
}
FileSelect_udp();
if (state)
{
    if (!(timer & 3))
    {
        sprites_fairy_idx = !sprites_fairy_idx;
    }
    var _CURSOR = 0;
    switch (state)
    {
        case State_MAIN:
            _CURSOR = Main_cursor;
            break;
        case State_REGISTER:
            _CURSOR = Register_cursor;
            break;
        case State_ELIMINATE:
            _CURSOR = Eliminate_cursor;
            break;
    }
    switch (state)
    {
        case State_MAIN:
            saveNameX = SAVE_NAME_X1;
            saveNameY = SAVE_NAME_Y1;
            doll_x = DOLL_X1;
            doll_y = DOLL_Y1;
            fairy_x = FAIRY_X1;
            fairy_y = FAIRY_Y1;
            fairy_y += (_CURSOR * SAVE_FILE_PAD);
            if (_CURSOR >= 3)
            {
                fairy_y += 8;
            }
            break;
        case State_REGISTER:
            saveNameX = SAVE_NAME_X2;
            saveNameY = SAVE_NAME_Y2;
            doll_x = DOLL_X2;
            doll_y = DOLL_Y2;
            fairy_x = FAIRY_X2;
            fairy_y = FAIRY_Y2;
            fairy_y += (_CURSOR * SAVE_FILE_PAD);
            cursor_name_x = CURSOR_NAME_X1 + (REGISTER_new_save_file_name << 3);
            cursor_name_y = CURSOR_NAME_Y1 + (SAVE_FILE_PAD * _CURSOR);
            cursor_char_x = CURSOR_CHAR_X1 + ((CharTable_cursor_char % CharTable_Text_CLMS) << 4);
            cursor_char_y = CURSOR_CHAR_Y1 + ((CharTable_cursor_char div CharTable_Text_CLMS) << 4);
            if (state == State_REGISTER)
            {
                cursor_char_y += 16;
            }
            break;
        case State_RANDO:
            saveNameX = SAVE_NAME_X2;
            saveNameY = SAVE_NAME_Y2 + RANDO_YOFF1;
            doll_x = DOLL_X2;
            doll_y = DOLL_Y2 + RANDO_YOFF1;
            fairy_x = FAIRY_X2;
            fairy_y = FAIRY_Y2 + RANDO_YOFF1;
            break;
        case State_ELIMINATE:
            saveNameX = SAVE_NAME_X2;
            saveNameY = SAVE_NAME_Y2;
            doll_x = DOLL_X2;
            doll_y = DOLL_Y2;
            fairy_x = FAIRY_X2;
            fairy_y = FAIRY_Y2;
            fairy_y += (_CURSOR * SAVE_FILE_PAD);
            break;
    }
}
