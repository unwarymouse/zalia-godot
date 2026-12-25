g.cutscene = 1;
if (g.ChangeRoom_timer > 0)
{
    exit;
}
g.pc_lock = 16777215;
THE_END_can_draw = 0;
triforce_can_draw = 0;
if (g.gui_state != g.gui_state_NONE)
{
    with (g.DIALOGUE_WINDOW)
    {
        drawX = viewXC() - ((CLMS >> 1) << 3);
        drawX = (drawX >> 3) << 3;
        drawY = global.pc.yt - (rows << 3);
        drawY -= 8;
        drawY = (drawY >> 3) << 3;
    }
}
if (!g.cutscene_part)
{
    g.cutscene_part = SUB_STATE_INIT_1A;
}
switch (g.cutscene_part)
{
    case SUB_STATE_INIT_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        g.pc_lock = 16777215;
        g.view_lock_rm = 15;
        g.view_lock |= g.view_lock_rm;
        set_camera_xy(g.rm_w_ - viewW_(), viewYT());
        GROUND_Y = (global.pc.spawn_yt >> 3) << 3;
        GROUND_Y = get_ground_y(viewXC(), GROUND_Y, 1, GROUND_Y + sprite_get_height(spr_Placement_16x32));
        CEILNG_Y = find_row_solid(1, viewXC() >> 3, (GROUND_Y >> 3) - 4, -1, 0, 8);
        CEILNG_Y = (CEILNG_Y + 1) << 3;
        var _CURTAIN_DEPTH = -144;
        var _i = ds_list_size(g.dl_pal_swap_depths) - 1;
        while (_i >= 0)
        {
            var _depth = ds_list_find_value(g.dl_pal_swap_depths, _i);
            var _idx = ds_list_find_index(g.dl_TILE_DEPTHS, _depth);
            if (!(_idx + 1))
            {
            }
            else
            {
                var _dk = ds_list_find_value(g.dl_TILE_DEPTH_NAMES, _idx);
                _dk += "_Depth_Layer_Name";
                _layer_name = val(ds_map_find_value(g.dm_tile_file, _dk), "UNDEFINED");
                if (is_undefined(_layer_name) || !string_pos(_layer_name, "CURTAIN"))
                {
                }
                else
                {
                    _CURTAIN_DEPTH = _depth;
                    break;
                }
            }
            _i--;
        }
        var _X = CURTAIN_CLM << 3;
        var _Y_START = (viewYC() >> 3) << 3;
        var _GRID_ROWS = ds_grid_height(dg_curtain);
        _i = CURTAIN_CLMS - 1;
        while (_i >= 0)
        {
            var _x = _X + (_i << 3);
            ds_grid_set(dg_curtain, _i, 5, _CURTAIN_DEPTH);
            var _y = get_ground_y(_x, _Y_START, 1, global.pc.spawn_yt + sprite_get_height(spr_Placement_16x32));
            _y = _y >> 3;
            ds_grid_set(dg_curtain, _i, 4, _y);
            ds_grid_set(dg_curtain, _i, 3, find_row_solid(1, _x >> 3, _y - 4, -1, 0, 8));
            ds_grid_set_post(dg_curtain, _i, 3, ds_grid_get(dg_curtain, _i, 3) + 1);
            ds_grid_set(dg_curtain, _i, 2, ds_grid_get(dg_curtain, _i, 3) + 4);
            if (curtain_lowest_row < ds_grid_get(dg_curtain, _i, 2))
            {
                curtain_lowest_row = ds_grid_get(dg_curtain, _i, 2);
            }
            ds_grid_set(dg_curtain, _i, 1, 0);
            _y = ds_grid_get(dg_curtain, _i, 2);
            _y -= 2;
            _y = _y << 3;
            var _tsrc = tile_layer_get_tsrc(_CURTAIN_DEPTH, _x, _y);
            if (_tsrc + 1)
            {
                ds_grid_set(dg_curtain, _i, 0, 1 + (_tsrc & 1));
            }
            else
            {
                ds_grid_set(dg_curtain, _i, 0, 0);
            }
            _i--;
        }
        g.cutscene_timer = 0;
        g.cutscene_part = SUB_STATE_INIT_2A;
        break;
    case SUB_STATE_INIT_2A:
        if (g.cutscene_timer)
        {
            break;
        }
        with (Zelda)
        {
            var _X = g.rm_w_;
            set_camera_xy(_X - viewW_(), viewYT());
            other.can_draw_L_and_Z = 1;
            xScale = -1;
            set_xy(id, _X + (8 * -xScale), y);
            global.pc.xScale = -xScale;
            set_xy(global.pc, x + (16 * xScale), y);
            if (pc_is_cucco())
            {
                with (global.pc)
                {
                    set_xy(id, other.x - 11, other.y - 3);
                }
                depth = global.pc.depth - 1;
            }
            sub_state = SUB_STATE_TALK1;
            g.cutscene_timer = other.DUR1;
            g.cutscene_part = other.SUB_STATE_DLOG_1A;
        }
        break;
    case SUB_STATE_DLOG_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        with (Zelda)
        {
            g.gui_state = g.gui_state_DIALOGUE1;
            g.dialogue_source = id;
            dialogue_datakey = "0Z_00_";
            dialogue_ver = "A";
            is_talking = 1;
            talked_to_count++;
            sub_state = SUB_STATE_TALK1;
        }
        g.DIALOGUE_WINDOW.depth = DLG_DEPTH;
        g.cutscene_timer = 4;
        g.cutscene_part = SUB_STATE_DLOG_1B;
        break;
    case SUB_STATE_DLOG_1B:
        if (g.cutscene_timer)
        {
            break;
        }
        if (!g.DIALOGUE_WINDOW.writ_char_pos)
        {
            break;
        }
        if (Zelda_update_talk_sound())
        {
            break;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part = SUB_STATE_CURT_1B;
        break;
    case SUB_STATE_CURT_1B:
        if (g.cutscene_timer)
        {
            break;
        }
        if (!Cutscene_GameEnd_1B_update_1a(3, 1, 2))
        {
            break;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part = SUB_STATE_KISS_1A;
        break;
    case SUB_STATE_KISS_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        var _DIST = 4;
        with (global.pc)
        {
            set_xy(id, x + (_DIST * xScale), y);
        }
        with (Zelda)
        {
            set_xy(id, x + (_DIST * xScale), y);
            sub_state = SUB_STATE_KISS;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part = SUB_STATE_OTHR_1A;
        break;
    case SUB_STATE_OTHR_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        g.cutscene_timer = 0;
        g.cutscene_part = SUB_STATE_OTHR_1B;
        break;
    case SUB_STATE_OTHR_1B:
        THE_END_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        audio_stop_sound(Audio.mus_rm_inst);
        var _BODY = get_audio_theme_track("_Credits");
        var _INTRO = get_audio_theme_track_intro(_BODY);
        var _MUSIC;
        if (_INTRO == _BODY)
        {
            _MUSIC = _BODY;
        }
        else
        {
            _MUSIC = _INTRO;
        }
        if (_INTRO != _BODY)
        {
            Audio.mus_rm_intr = _INTRO;
        }
        Audio.mus_rm_body = _BODY;
        var _will_loop = val(ds_map_find_value(Audio.dm, audio_get_name(_MUSIC) + "_Loop"), _INTRO == _BODY);
        if (!_will_loop)
        {
            Audio.mus_rm_intr = 0;
            Audio.mus_rm_body = 0;
        }
        aud_play_sound(_MUSIC, Audio.PRIORITY_TOP, _will_loop, -1, "_Credits");
        g.cutscene_timer = DUR1;
        g.cutscene_part = SUB_STATE_CURT_2A;
        break;
    case SUB_STATE_CURT_2A:
        THE_END_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        g.cutscene_timer = 0;
        g.cutscene_part = SUB_STATE_CURT_2B;
        break;
    case SUB_STATE_CURT_2B:
        THE_END_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        if (!Cutscene_GameEnd_1B_update_1a(3, 1, 0))
        {
            break;
        }
        g.menu_state = g.DIALOGUE_WINDOW.SUB_STATE_CLOS1;
        can_draw_L_and_Z = 0;
        g.cutscene_timer = DUR1;
        g.cutscene_part = SUB_STATE_CURT_3A;
        break;
    case SUB_STATE_CURT_3A:
        if (g.cutscene_timer)
        {
            break;
        }
        var _pillar_found = 0;
        var _dir = 1;
        var _IDX1 = ds_grid_width(dg_curtain) >> 1;
        var _idx2 = _IDX1 - !_dir;
        for (var _i = 0; _i < 2; _i++)
        {
            for (var _j = 0; _j < _IDX1; _j++)
            {
                var _idx = _idx2 + (_j * _dir);
                if (_pillar_found)
                {
                    ds_grid_set(dg_curtain, _idx, 0, 0);
                }
                else if (!ds_grid_get(dg_curtain, _idx, 0))
                {
                    _pillar_found = 1;
                }
            }
            _pillar_found = 0;
            _dir = -_dir;
            _idx2 = _IDX1 - !_dir;
        }
        g.DIALOGUE_WINDOW.depth = DLG_DEPTH_DEF;
        g.cutscene_timer = 0;
        g.cutscene_part = SUB_STATE_CURT_3B;
        break;
    case SUB_STATE_CURT_3B:
        if (g.cutscene_timer)
        {
            break;
        }
        if (!Cutscene_GameEnd_1B_update_1a(3, -1, 4))
        {
            break;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_timer += 2;
        g.cutscene_part = SUB_STATE_CRDT_1A;
        break;
    case SUB_STATE_CRDT_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_STAF_PAL_POS, PAL_LEN, CREDITS_STAF_PAL1));
        ds_grid_set(dg_CREDITS, 0, 3, 1);
        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR3);
        ds_grid_set(dg_CREDITS, 0, 0, 1);
        g.cutscene_timer = 0;
        g.cutscene_part = SUB_STATE_CRDT_1B;
        break;
    case SUB_STATE_CRDT_1B:
        if (g.cutscene_timer)
        {
            break;
        }
        if (ds_grid_get(dg_CREDITS, 0, 2))
        {
            ds_grid_set_post(dg_CREDITS, 0, 2, ds_grid_get(dg_CREDITS, 0, 2) - 1);
            if (!ds_grid_get(dg_CREDITS, 0, 2))
            {
                if (ds_grid_get(dg_CREDITS, 0, 3) && !(ds_grid_get(dg_CREDITS, 0, 3) & 1) && ds_grid_get(dg_CREDITS, 0, 1) == 0)
                {
                    ds_grid_set_post(dg_CREDITS, 0, 3, ds_grid_get(dg_CREDITS, 0, 3) + 1);
                }
                ds_grid_set_post(dg_CREDITS, 0, 1, ds_grid_get(dg_CREDITS, 0, 1) + 1);
                switch (ds_grid_get(dg_CREDITS, 0, 1))
                {
                    case 1:
                        ds_grid_set(dg_CREDITS, 0, 4, 1);
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL1));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 2:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL2));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 3:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL3));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 4:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL4));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR1);
                        break;
                    case 5:
                        ds_grid_set(dg_CREDITS, 0, 5, 1);
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL1));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 6:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL2));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 7:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL3));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 8:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL4));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR1);
                        if (ds_grid_get(dg_CREDITS, 0, 0) == (CREDITS_COUNT1 - 2))
                        {
                            ds_grid_set(dg_CREDITS, 0, 3, 0);
                        }
                        if (ds_grid_get(dg_CREDITS, 0, 0) == (CREDITS_COUNT1 - 1))
                        {
                            ds_grid_set(dg_CREDITS, 0, 0, CREDITS_COUNT1);
                        }
                        break;
                    case 9:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL3));
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL3));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 10:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL2));
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL2));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        if ((ds_grid_get(dg_CREDITS, 0, 0) + 1) < CREDITS_COUNT1 && ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), 5) != ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0) + 1, 5))
                        {
                            ds_grid_set_post(dg_CREDITS, 0, 3, ds_grid_get(dg_CREDITS, 0, 3) + 1);
                        }
                        break;
                    case 11:
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL1));
                        change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL1));
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR2);
                        break;
                    case 12:
                        ds_grid_set_post(dg_CREDITS, 0, 0, ds_grid_get(dg_CREDITS, 0, 0) + 1);
                        ds_grid_set(dg_CREDITS, 0, 1, 0);
                        ds_grid_set(dg_CREDITS, 0, 2, CREDITS_DUR3);
                        ds_grid_set(dg_CREDITS, 0, 4, 0);
                        ds_grid_set(dg_CREDITS, 0, 5, ds_grid_get(dg_CREDITS, 0, 4));
                        break;
                }
            }
        }
        var _CAN_SKIP_TO_END = 0;
        if (Input.Pause_pressed && (ds_grid_get(dg_CREDITS, 0, 0) > 1 || ds_grid_get(dg_CREDITS, 0, 1) >= 9))
        {
            _CAN_SKIP_TO_END = 1;
            change_pal(strReplaceAt(p.pal_rm_new, CREDITS_TITL_PAL_POS, PAL_LEN, CREDITS_TITL_PAL4));
            change_pal(strReplaceAt(p.pal_rm_new, CREDITS_NAME_PAL_POS, PAL_LEN, CREDITS_NAME_PAL4));
        }
        if (ds_grid_get(dg_CREDITS, 0, 0) >= CREDITS_COUNT1 || _CAN_SKIP_TO_END)
        {
            ds_grid_set(dg_CREDITS, 0, 1, 0);
            ds_grid_set(dg_CREDITS, 0, 3, 0);
            ds_grid_set(dg_CREDITS, 0, 4, 1);
            ds_grid_set(dg_CREDITS, 0, 5, ds_grid_get(dg_CREDITS, 0, 4));
            ds_grid_set(dg_CREDITS, 0, 0, CREDITS_COUNT1 - 1);
            g.cutscene_timer = 32;
            g.cutscene_part = SUB_STATE_TRIF_1A;
        }
        break;
    case SUB_STATE_TRIF_1A:
        if (g.cutscene_timer)
        {
            break;
        }
        triforce_can_draw = 1;
        triforce_pal_update();
        g.cutscene_timer = 8;
        g.cutscene_part = SUB_STATE_RPLY_1A;
        break;
    case SUB_STATE_RPLY_1A:
        triforce_can_draw = 1;
        triforce_pal_update();
        if (g.cutscene_timer)
        {
            break;
        }
        if (Input.Pause_pressed || Input.Magic_pressed)
        {
            audio_stop_sound(Audio.mus_rm_inst);
            Audio.mus_rm_body = 0;
            global.QuestTimer_state = 0;
            spawn_data_set_default();
            if (Input.Pause_pressed)
            {
                var _FILE_NUM = f.file_num;
                var _QUEST_NUM = 2;
                var _Cucco_SKILLS = f.Cucco_skills;
                var _CuccoSpell2_ACQUIRED = g.CuccoSpell2_Acquired;
                var _SKILLS = f.skills;
                var _SPELLS = f.spells;
                var _ATTACK_LEVEL = f.level_atk;
                var _MAGIC_LEVEL = f.level_mag;
                var _LIFE_LEVEL = f.level_lif;
                f.game_completed_count++;
                init_new_save_file(_FILE_NUM, _QUEST_NUM);
                f.Cucco_skills = _Cucco_SKILLS;
                g.CuccoSpell2_Acquired = _CuccoSpell2_ACQUIRED;
                if (_CuccoSpell2_ACQUIRED)
                {
                    set_saved_value(_FILE_NUM, "_Cucco_Spell02_Acquired", _CuccoSpell2_ACQUIRED);
                }
                if (_Cucco_SKILLS)
                {
                    set_saved_value(_FILE_NUM, "_Skill_Cucco", _Cucco_SKILLS);
                }
                f.skills = _SKILLS;
                f.spells = _SPELLS;
                f.level_atk = _ATTACK_LEVEL;
                f.level_mag = _MAGIC_LEVEL;
                f.level_lif = _LIFE_LEVEL;
                set_saved_value(_FILE_NUM, f.SDNAME_skills, _SKILLS);
                set_saved_value(_FILE_NUM, f.SDNAME_spells, _SPELLS);
                set_saved_value(_FILE_NUM, f.SDNAME_level_atk, _ATTACK_LEVEL);
                set_saved_value(_FILE_NUM, f.SDNAME_level_mag, _MAGIC_LEVEL);
                set_saved_value(_FILE_NUM, f.SDNAME_level_lif, _LIFE_LEVEL);
                f.cont_run_town_num = 0;
                set_saved_value(_FILE_NUM, "_Save_Town_Num", f.cont_run_town_num);
                var _SEED = get_saved_value(_FILE_NUM, get_file_seed_dk(_FILE_NUM, _QUEST_NUM), undefined);
                if (is_undefined(_SEED))
                {
                    _SEED = val(ds_map_find_value(f.dm_rando, "_Rando_Seed"), 0);
                    if (f.quest_num == 1)
                    {
                        _SEED ^= 4294967295;
                    }
                }
                ds_map_clear(g.dm_RandoHintsRecorder);
                var _RANDO_DATA_FILE_NAME = ds_list_find_value(f.dl_FILE_NAME_PREFIX, _FILE_NUM - 1) + "_Rando" + "_Data" + ".txt";
                if (file_exists(_RANDO_DATA_FILE_NAME))
                {
                    var _file = file_text_open_read(working_directory + _RANDO_DATA_FILE_NAME);
                    var _file_data = file_text_read_string(_file);
                    file_text_close(_file);
                    var _dm_rando_full = json_decode(_file_data);
                    if (_dm_rando_full != -1)
                    {
                        if (!is_undefined(ds_map_find_value(_dm_rando_full, "_Found_Hint")))
                        {
                            ds_map_delete(_dm_rando_full, "_Found_Hint");
                        }
                        _file = file_text_open_write(working_directory + _RANDO_DATA_FILE_NAME);
                        file_text_write_string(_file, json_encode(_dm_rando_full));
                        file_text_close(_file);
                        ds_map_destroy(_dm_rando_full);
                        _dm_rando_full = undefined;
                    }
                }
                if (val(ds_map_find_value(global.dm_save_file, "_CanUseStartWithSelections")))
                {
                    var _items = get_saved_value(_FILE_NUM, f.SDNAME_items, 0);
                    _items |= val(ds_map_find_value(global.dm_save_file_settings, "_File_Start_Items"));
                    if (_items)
                    {
                        set_saved_value(_FILE_NUM, f.SDNAME_items, _items);
                    }
                    var _START_CONT_HP = val(ds_map_find_value(global.dm_save_file_settings, "_File_Start_Container_HP"));
                    if (_START_CONT_HP >= cont_cnt_hp())
                    {
                        var _val = "";
                        for (var _i = 1; _i <= _START_CONT_HP; _i++)
                        {
                            for (var _j = 1; _j <= f.CONT_PIECE_PER_HP; _j++)
                            {
                                _val += (hex_str(_i) + hex_str(_j));
                            }
                        }
                        set_saved_value(_FILE_NUM, f.SDNAME_cont_pieces_hp, _val);
                    }
                    var _START_CONT_MP = val(ds_map_find_value(global.dm_save_file_settings, "_File_Start_Container_MP"));
                    if (_START_CONT_MP >= cont_cnt_mp())
                    {
                        var _val = "";
                        for (var _i = 1; _i <= _START_CONT_MP; _i++)
                        {
                            for (var _j = 1; _j <= f.CONT_PIECE_PER_MP; _j++)
                            {
                                _val += (hex_str(_i) + hex_str(_j));
                            }
                        }
                        set_saved_value(_FILE_NUM, f.SDNAME_cont_pieces_mp, _val);
                    }
                    var _DOLL_COUNT = val(ds_map_find_value(global.dm_save_file_settings, "_File_Start_Dolls"));
                    if (_DOLL_COUNT)
                    {
                        for (var _i = 1; _i <= _DOLL_COUNT; _i++)
                        {
                            var _item_id = ds_map_find_value(f.dm_1up_doll, hex_str(_i) + "_Item" + "_ID");
                            if (!is_undefined(_item_id))
                            {
                                ds_map_set(f.dm_1up_doll, _item_id + "_Acquired", 1);
                            }
                        }
                        var _val = json_encode(f.dm_1up_doll);
                        set_saved_value(_FILE_NUM, f.SDNAME_linkDolls, _val);
                    }
                }
                with (instance_create(0, 0, Rando))
                {
                    Rando_randomize_file(_FILE_NUM, _QUEST_NUM, _SEED, json_encode(global.dm_save_file_settings));
                    instance_destroy();
                }
            }
            g.cutscene_timer = DUR1;
            g.cutscene_part = SUB_STATE_RSET_1A;
        }
        break;
    case SUB_STATE_RSET_1A:
        g.surf.draw_clear_color = p.C_BLK1;
        if (g.cutscene_timer)
        {
            break;
        }
        goto_title_rm();
        exit;
        break;
}
with (global.pc)
{
    can_draw_self = 0;
    if (!other.can_draw_L_and_Z)
    {
        break;
    }
    PC_set_behavior(behavior_POSE1);
    PC_udp();
    xScale = 1;
}
with (Zelda)
{
    can_draw_self = 0;
    if (!other.can_draw_L_and_Z)
    {
        break;
    }
    update_EF11();
    xScale = -global.pc.xScale;
    with (global.pc)
    {
        other.depth = depth - 1;
    }
}
