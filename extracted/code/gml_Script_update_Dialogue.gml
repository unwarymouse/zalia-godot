if (!g.dialogue_source)
{
    g.pc_lock = 0;
    global.pc.in_restore_house = 0;
    g.gui_state = g.gui_state_NONE;
    g.menu_built_count = 0;
    g.menu_state = 0;
    g.dialogue_source = -4;
    dialogue = dialogue_DEF;
    exit;
}
if (timer)
{
    timer--;
}
var _TYPE = object_get_name(g.dialogue_source.object_index);
_TYPE += hex_str(g.dialogue_source.ver);
_TYPE = val(ds_map_find_value(dm_dialogue, _TYPE + "_Type"));
var _SAVING_GAME = _TYPE == TYPE_SAVER && g.gui_state == g.gui_state_DIALOGUE2;
var _TYPE_ZELDA = _TYPE == TYPE_ZLDA1 || _TYPE == TYPE_ZLDA2;
if (_TYPE_ZELDA)
{
    g.gui_window_can_draw = 0;
    writ_snd = 0;
}
else
{
    writ_snd = get_audio_theme_track("_TypeChar");
}
if (!g.menu_state)
{
    g.menu_state = SUB_STATE_OPEN0;
}
switch (g.menu_state)
{
    case SUB_STATE_OPEN0:
        g._UxU_ = irandom((ds_grid_width(g.dg_YxY_) >> 1) - 1);
        if (_SAVING_GAME)
        {
            var _START_TIME = current_time;
            repeat (1)
            {
                show_debug_message("");
            }
            show_debug_message("update_Dialogue(). Save START");
            if (g.mod_ContinueFrom & (g.mod_ContinueFrom_TWN1 | g.mod_ContinueFrom_TWN2))
            {
                f.cont_run_town_num = g.town_num;
            }
            file_save(f.file_num, 0);
            set_saved_value(f.file_num, "_Save_Town_Num", f.cont_run_town_num);
            if (g.mod_RetainXPWithSaveNPC)
            {
                set_saved_value(f.file_num, "_XP", clamp((f.xp + f.xpPending) - f.xpDrain, 0, 9999));
            }
            show_debug_message("update_Dialogue(). Save END. " + string(current_time - _START_TIME));
            repeat (1)
            {
                show_debug_message("");
            }
        }
        g.dialogue_source.HylianText_read = 0;
        timer = 0;
        g.menu_state = SUB_STATE_OPEN1;
        break;
    case SUB_STATE_OPEN1:
        if (timer)
        {
            break;
        }
        if (g.gui_window_can_draw)
        {
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
        }
        timer = 2;
        g.menu_state = SUB_STATE_CSTR1;
        break;
    case SUB_STATE_CSTR1:
        if (timer)
        {
            break;
        }
        cursor_option = 0;
        dialogue = dialogue_DEF;
        add_char_tmr = 0;
        writ_char_pos = 0;
        writ_line_idx = 0;
        writ_line_char_pos = 0;
        writ_dlg = "";
        var _i = ds_list_size(dl_lines_written) - 1;
        while (_i >= 0)
        {
            ds_list_set(dl_lines_written, _i, "");
            _i--;
        }
        drawX = get_menu_x();
        drawY = viewYT() + Y_BASE;
        if (g.gui_state == g.gui_state_DIALOGUE3)
        {
            rows = ROWS_SHOP;
        }
        else
        {
            rows = ROWS_DEF;
        }
        g.menu_built_count = min(g.menu_built_count + 1, rows >> 1);
        if (g.menu_built_count >= (rows >> 1))
        {
            g.menu_state = SUB_STATE_DLG_0;
        }
        break;
    case SUB_STATE_DLG_0:
        var _dialogue_is_special = 0;
        var _val = ds_list_find_value(f.dl_save_names, f.file_num - 1);
        var _i = string_length(_val);
        while (_i >= 1)
        {
            if (string_char_at(_val, _i) != " ")
            {
                _val = string_copy(_val, 1, _i);
                break;
            }
            _i--;
        }
        var _SAVE_FILE_NAME = _val;
        dialogue_ver = "A";
        update_Dialogue_1a();
        var _DIALOGUE_DK = g.dialogue_source.dialogue_datakey + dialogue_ver;
        dialogue = val(ds_map_find_value(dm_dialogue, _DIALOGUE_DK), dialogue_DEF);
        var _RandoHint_dialogue_dk = undefined;
        if (global.RandoHints_enabled)
        {
            if (val(ds_map_find_value(global.dm_save_file_settings, "_Zelda_Hint")) && ((_TYPE == TYPE_ZLDA2 && dialogue_ver == "01") || g.dialogue_source.dialogue_datakey == "_Zelda_Hint"))
            {
                _dialogue_is_special = 1;
                _RandoHint_dialogue_dk = "_Zelda_Hint";
                dialogue = val(ds_map_find_value(f.dm_rando, _RandoHint_dialogue_dk + "_Dialogue"));
            }
            else if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
            {
                _val = ds_map_find_value(f.dm_rando, "_Rando_Hint" + g.dialogue_source.dialogue_datakey);
                if (!is_undefined(_val))
                {
                    _dialogue_is_special = 1;
                    _RandoHint_dialogue_dk = g.dialogue_source.dialogue_datakey;
                    dialogue = _val;
                }
                else if (val(ds_map_find_value(dm_dialogue, _DIALOGUE_DK + "_Hint")))
                {
                    if (g.town_name == "_Rauru" || g.town_name == "_Saria" || g.town_name == "_Darunia")
                    {
                        dialogue = "SORRY,<NOTHING.";
                    }
                    else
                    {
                        dialogue = "SORRY.<I KNOW<NOTHING.";
                    }
                }
            }
        }
        if (!is_undefined(_RandoHint_dialogue_dk))
        {
            var _num = val(ds_map_find_value(f.dm_rando, "_Rando_Hint" + _RandoHint_dialogue_dk + "_Hint" + "_Num"));
            if (_num)
            {
                var _dialogue = ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Dialogue");
                if (is_undefined(_dialogue))
                {
                    ds_map_set(g.dm_RandoHintsRecorder, "_Found_Hint_Num", val(ds_map_find_value(g.dm_RandoHintsRecorder, "_Found_Hint_Num"), "") + hex_str(_num));
                    _dialogue = dialogue;
                    _dialogue = string_replace_all(_dialogue, "<", " ");
                    _dialogue = string_replace_all(_dialogue, ">", " ");
                    ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Dialogue", _dialogue);
                    var _item = val(ds_map_find_value(f.dm_rando, "_Rando_Hint" + hex_str(_num) + "_Item"), "UNDEFINED");
                    ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Item", _item);
                    _item = string_letters(_item);
                    _pos = string_pos(_item, _dialogue);
                    if (_pos > 1)
                    {
                        ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Text" + "01", string_copy(_dialogue, 1, _pos - 1));
                    }
                    else
                    {
                        ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Text" + "01", "");
                    }
                    _pos += string_length(_item);
                    if (string_length(_dialogue) >= _pos)
                    {
                        ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Text" + "02", strR(_dialogue, _pos));
                    }
                    else
                    {
                        ds_map_set(g.dm_RandoHintsRecorder, "_Hint" + hex_str(_num) + "_Text" + "02", "");
                    }
                }
            }
        }
        switch (g.dialogue_source.object_index)
        {
            case NPC_4:
                if (g.dialogue_source.ver == 1 && dialogue_ver == "A" && !irandom(2048))
                {
                    _dialogue_is_special = 1;
                    dialogue = "WOULD YOU<LIKE ORC<MASSAGE?";
                }
                break;
            case NPC_B:
                if (dialogue_ver == "A")
                {
                    _dialogue_is_special = 1;
                    dialogue = string(g.dialogue_source.COST) + dialogue;
                }
                break;
            case NPC_7:
                if (dialogue_ver == "D")
                {
                    _dialogue_is_special = 1;
                    var _DATAKEY = "_Boulder_Circle_Order";
                    _DATAKEY += (hex_str(g.town_num) + "_Dialogue");
                    var _CARDINAL_DIR = val(ds_map_find_value(f.dm_quests, _DATAKEY), "...");
                    var _str1 = "TH";
                    switch (g.town_num)
                    {
                        case 1:
                            _str1 = "ST";
                            break;
                        case 2:
                            _str1 = "ND";
                            break;
                        case 3:
                            _str1 = "RD";
                            break;
                    }
                    dialogue = "BOULDER<";
                    dialogue += "CIRCLE...>";
                    dialogue += (string(g.town_num) + _str1 + " IS" + "<");
                    dialogue += _CARDINAL_DIR;
                }
                break;
        }
        if (global.Halloween1_enabled && !_dialogue_is_special)
        {
            var _dk = ds_map_find_value(dm_dialogue, "_Halloween" + g.dialogue_source.dialogue_datakey);
            if (!is_undefined(_dk))
            {
                dialogue = val(ds_map_find_value(dm_dialogue, _dk + dialogue_ver), dialogue);
            }
        }
        var _pos = string_pos(global.USE_PLAYER_NAME_INDICATOR, dialogue);
        if (_pos)
        {
            dialogue = strReplaceAt(dialogue, _pos, string_length(global.USE_PLAYER_NAME_INDICATOR), _SAVE_FILE_NAME);
        }
        switch (val(ds_map_find_value(dm_dialogue, _DIALOGUE_DK + "_DynamicDialogue" + "_Type")))
        {
            case "A":
                _dk1 = ds_map_find_value(dm_dialogue, _DIALOGUE_DK + "_DynamicDialogue" + "_Datakey");
                if (!is_undefined(_dk1))
                {
                    if (string_length(_SAVE_FILE_NAME) <= val(ds_map_find_value(dm_dialogue, _dk1 + "A" + "_Character" + "_Limit"), 8))
                    {
                        _dk2 = _dk1 + "A";
                    }
                    else
                    {
                        _dk2 = _dk1 + "B";
                    }
                    _val = ds_map_find_value(dm_dialogue, _dk2);
                    if (!is_undefined(_val))
                    {
                        dialogue = _val;
                        _pos = string_pos(global.USE_PLAYER_NAME_INDICATOR, dialogue);
                        if (_pos)
                        {
                            dialogue = strReplaceAt(dialogue, _pos, string_length(global.USE_PLAYER_NAME_INDICATOR), _SAVE_FILE_NAME);
                        }
                    }
                }
                break;
        }
        dlg_line_cnt = 1;
        dlg_line_cnt += string_count(g.CHAR_END_LINE1, dialogue);
        dlg_line_cnt += string_count(g.CHAR_END_LINE2, dialogue);
        ds_grid_resize(dg_dlg, 1, 3);
        ds_grid_clear(dg_dlg, 0);
        var _LEN = string_length(dialogue);
        var _char = "";
        var _idx = 0;
        for (_i = 0; _i < _LEN; _i++)
        {
            _char = string_char_at(dialogue, _i + 1);
            if (_char == g.CHAR_END_LINE1 || _char == g.CHAR_END_LINE2)
            {
                ds_grid_set(dg_dlg, _idx, 2, _char);
                ds_grid_resize(dg_dlg, ++_idx + 1, ds_grid_height(dg_dlg));
            }
            else if (ds_grid_get(dg_dlg, _idx, 0) == 0)
            {
                ds_grid_set(dg_dlg, _idx, 0, _char);
            }
            else
            {
                ds_grid_set(dg_dlg, _idx, 0, ds_grid_get(dg_dlg, _idx, 0) + _char);
            }
        }
        _i = ds_grid_width(dg_dlg) - 1;
        while (_i >= 0)
        {
            ds_grid_set(dg_dlg, _i, 1, string_length(ds_grid_get(dg_dlg, _i, 0)));
            _i--;
        }
        text_x_off = TEXT_X_OFF;
        text_y_off = TEXT_Y_OFF;
        if (dlg_line_cnt == MAX_LINES)
        {
            text_y_off += -4;
        }
        else if (dlg_line_cnt == (MAX_LINES - 1))
        {
            text_y_off += 2;
        }
        else
        {
            text_y_off += 4;
        }
        add_char_tmr = ds_grid_get(dg_DIALOGUE_DELAYS, g.mod_DLG_SPEED, 0);
        timer = 0;
        g.menu_state = SUB_STATE_DLG_1;
        break;
    case SUB_STATE_DLG_1:
        if (timer)
        {
            break;
        }
        timer = 0;
        g.menu_state = SUB_STATE_TALK1;
        break;
    case SUB_STATE_TALK1:
        if (timer)
        {
            break;
        }
        g._0766 = 0;
        var _datakey = g.dialogue_source.dialogue_datakey + dialogue_ver + "_Skip" + "_Type";
        var _SKIP_TYPE = val(ds_map_find_value(dm_dialogue, _datakey), SkipType_CLOSE);
        if (Input.Attack_pressed && _SKIP_TYPE == SkipType_CLOSE)
        {
            if (g.gui_state == g.gui_state_DIALOGUE2)
            {
                g.menu_state = SUB_STATE_ACTN1;
            }
            else
            {
                g.menu_state = SUB_STATE_ACTN2;
            }
            break;
        }
        if (add_char_tmr)
        {
            if (!Input.Attack_pressed || _SKIP_TYPE == SkipType_NONE)
            {
                add_char_tmr--;
                break;
            }
        }
        g._0766 = 1;
        var _LEN = string_length(dialogue);
        if (writ_char_pos < _LEN)
        {
            var _C3 = _SKIP_TYPE == SkipType_TOEND && Input.Attack_pressed && writ_char_pos;
            var _WRIT_SND = writ_snd;
            if (_TYPE == TYPE_ZLDA1)
            {
                _WRIT_SND = 0;
            }
            var _char = 0;
            var _char2 = 0;
            var _last = writ_char_pos + 1;
            if (_C3)
            {
                _last = _LEN;
            }
            while (writ_char_pos < _last)
            {
                writ_char_pos++;
                writ_line_char_pos++;
                _char = string_char_at(dialogue, writ_char_pos);
                _char2 = string_char_at(dialogue, writ_char_pos + 1);
                if (!_C3 && _char == g.CHAR_BLANK && _char2 == g.CHAR_BLANK && _last < _LEN)
                {
                    _last++;
                }
                if (_char == g.CHAR_END_LINE1 || _char == g.CHAR_END_LINE2)
                {
                    writ_line_idx++;
                    writ_line_char_pos = 0;
                }
                else
                {
                    if (_char == g.CHAR_BLANK)
                    {
                        _char2 = " ";
                    }
                    else
                    {
                        _char2 = _char;
                    }
                    ds_list_set(dl_lines_written, writ_line_idx, ds_list_find_value(dl_lines_written, writ_line_idx) + _char2);
                    writ_dlg += _char2;
                }
            }
            if (!_C3)
            {
                if (_TYPE == TYPE_ZLDA1)
                {
                    if (_char == " ")
                    {
                        add_char_tmr = 0;
                    }
                    else
                    {
                        add_char_tmr = ds_grid_get(dg_DIALOGUE_DELAYS, g.mod_DLG_SPEED, 4);
                    }
                    break;
                }
                if (_char == g.CHAR_END_LINE1)
                {
                    add_char_tmr = ds_grid_get(dg_DIALOGUE_DELAYS, g.mod_DLG_SPEED, 2);
                }
                else if (_char == g.CHAR_END_LINE2)
                {
                    add_char_tmr = ds_grid_get(dg_DIALOGUE_DELAYS, g.mod_DLG_SPEED, 3);
                }
                else if (_TYPE == TYPE_ZLDA2)
                {
                    add_char_tmr = 12;
                }
                else
                {
                    add_char_tmr = ds_grid_get(dg_DIALOGUE_DELAYS, g.mod_DLG_SPEED, 1);
                }
                if (_WRIT_SND && _char != g.CHAR_BLANK && _char != 0)
                {
                    aud_play_sound(_WRIT_SND);
                }
            }
            break;
        }
        if (_TYPE == TYPE_ZLDA1)
        {
            break;
        }
        if (_SAVING_GAME)
        {
            aud_play_sound(get_audio_theme_track("_SaveGame"), -1, 0, -1, "_SaveGame");
        }
        g.menu_state = SUB_STATE_ACTN0;
        break;
    case SUB_STATE_ACTN0:
        if (timer)
        {
            break;
        }
        if (_TYPE == TYPE_SPELL || _TYPE == TYPE_SKILL)
        {
            var _GET_SPELL = _TYPE == TYPE_SPELL && dialogue_ver == "A";
            var _GET_SKILL = _TYPE == TYPE_SKILL && dialogue_ver == "A";
            var _YB = global.pc.yb;
            var _DURATION1 = 64;
            var _DURATION2 = _DURATION1 + 128;
            if (_GET_SPELL)
            {
                g.temp_timer1 = _DURATION2 + 1;
            }
            else if (_GET_SKILL)
            {
                g.temp_timer1 = _DURATION2 + 1;
            }
            else
            {
                g.temp_timer1 = 0;
            }
            if (_GET_SPELL)
            {
                if (g.mod_WISEMEN_CAST_SPELL)
                {
                    if (g.dialogue_source.give_spell)
                    {
                        cast_spell(g.dialogue_source.give_spell);
                    }
                    if (g.mod_PC_CUCCO_1 && g.dialogue_source.give_spell == 8 && pc_is_cucco())
                    {
                        if (g.dialogue_source.ver == 2)
                        {
                            f.Cucco_skills |= f.CuccoSkill_THRUST_D;
                            f.Cucco_skills |= f.CuccoSkill_THRUST_U;
                            f.Cucco_skills |= f.CuccoSkill_BREAK1;
                            f.Cucco_skills |= f.CuccoSkill_PROJ1;
                            f.Cucco_skills |= f.CuccoSkill_PROJ2;
                            g.CuccoSpell2_Acquired = 1;
                            g.CuccoSpell2_Active = 1;
                            g.spells_active |= 8;
                        }
                        with (global.pc)
                        {
                            var _Y = _YB - (Cucco_H >> 1);
                            set_xy(id, x, _Y);
                            hspd = 0;
                            vspd = 0;
                        }
                    }
                }
                else
                {
                    aud_play_sound(get_audio_theme_track("_Cast_Spell"));
                }
            }
            if (_GET_SPELL)
            {
                p.Flash_Pal_timer = _DURATION1;
                p.Flash_Bgr_timer = _DURATION1;
                p.SpellFlash_PC_timer = _DURATION1;
                g.dialogue_source.CastSpellSprite_timer = g.dialogue_source.CastSpellSprite_DURATION;
            }
            if (_GET_SKILL)
            {
                p.Flash_Bgr_timer = _DURATION1;
                aud_play_sound(get_audio_theme_track("_Cast_Spell"));
            }
            if (g.mod_WISEMEN_RESTORE_MP && _TYPE == TYPE_SPELL && f.mp < get_stat_max("_Magic"))
            {
                g.StatRestore_timer_mp = max(255, get_stat_max("_Magic"));
            }
            if (_GET_SPELL || _GET_SKILL)
            {
                g.menu_state = SUB_STATE_ACTN1;
            }
            else
            {
                g.menu_state = SUB_STATE_ACTN2;
            }
        }
        else if (g.gui_state == g.gui_state_DIALOGUE3 && isVal(_TYPE, TYPE_GAME1, TYPE_GAME2, TYPE_GAME3, TYPE_SHOP1))
        {
            if (bitCount(cursor_option & 3) != 1)
            {
                cursor_option = Input.L;
            }
            if (Input.Pause_pressed)
            {
                aud_play_sound(get_audio_theme_track("_CursorFileSelect"));
                timer = 2;
                g.menu_state = SUB_STATE_CLOS0;
            }
            else
            {
                if (tmr_cursor_1)
                {
                    tmr_cursor_1--;
                }
                if (Input.heldH && Input.heldH != cursor_option && !tmr_cursor_1)
                {
                    cursor_option ^= 3;
                    tmr_cursor_1 = 7;
                    aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
                }
            }
        }
        else if (val(ds_map_find_value(dm_dialogue, g.dialogue_source.dialogue_datakey + "A" + "_Font"), ds_list_find_value(global.dl_game_font, global.game_font_idx)) == 650 && !g.dialogue_source.HylianText_read && f.items & 1024)
        {
            g.dialogue_source.HylianText_read = 1;
            aud_play_AdvanceDialogue();
            timer = 32;
            g.menu_state = SUB_STATE_CSTR1;
        }
        else if (g.gui_state == g.gui_state_DIALOGUE2)
        {
            g.menu_state = SUB_STATE_ACTN1;
        }
        else
        {
            g.menu_state = SUB_STATE_ACTN2;
        }
        break;
    case SUB_STATE_ACTN1:
        if (timer)
        {
            break;
        }
        if (_TYPE == TYPE_HEART || _TYPE == TYPE_MAGIC)
        {
            if (_TYPE == TYPE_HEART && f.hp < get_stat_max("_Heart"))
            {
                g.StatRestore_timer_hp = max(get_stat_max("_Heart"), 255);
            }
            if (_TYPE == TYPE_MAGIC && f.mp < get_stat_max("_Magic"))
            {
                g.StatRestore_timer_mp = max(get_stat_max("_Magic"), 255);
            }
            g.menu_state = SUB_STATE_ACTN2;
            break;
        }
        if (_TYPE == TYPE_SPELL || _TYPE == TYPE_SKILL)
        {
            if (g.temp_timer1)
            {
                g.temp_timer1--;
            }
            else
            {
                aud_play_sound(get_audio_theme_track("_GetSpell"), -1, 0, -1, "_GetSpell");
                if (_TYPE == TYPE_SPELL)
                {
                    g.pc_lock = 0;
                    global.pc.in_restore_house = 0;
                    g.PAUSE_MENU.state = g.PAUSE_MENU.state_SPELL;
                    g.menu_built_count = 0;
                    g.menu_state = 1;
                    g.gui_state = g.gui_state_PAUSE;
                }
                else
                {
                    g.menu_state = SUB_STATE_ACTN2;
                }
            }
        }
        else
        {
            g.menu_state = SUB_STATE_ACTN2;
        }
        break;
    case SUB_STATE_ACTN2:
        if (timer)
        {
            break;
        }
        if (_TYPE == TYPE_ZLDA1)
        {
            g.menu_state = SUB_STATE_CLOS0;
            break;
        }
        if (is_ver(g.dialogue_source, 145, 8))
        {
            if (Input.Attack_pressed && val(ds_map_find_value(f.dm_quests, "_Scroblin_Open_Path")))
            {
                with (Exit)
                {
                    if (exitName == (g.rm_name + "00"))
                    {
                        if (!open)
                        {
                            if (val(ds_map_find_value(f.dm_quests, "_Scroblin_Open_Path")) == 1)
                            {
                                aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
                            }
                            ds_map_set(f.dm_quests, "_Scroblin_Open_Path", 2);
                            aud_play_combo1(7);
                        }
                        open = 1;
                        doorway_spr = g.Doorway1_SPR;
                        break;
                    }
                }
            }
        }
        if (g._0766 && !Input.Attack_pressed)
        {
            break;
        }
        g.menu_state = SUB_STATE_CLOS0;
        break;
    case SUB_STATE_CLOS0:
        if (timer)
        {
            break;
        }
        g.menu_state = SUB_STATE_DSTR1;
        break;
    case SUB_STATE_DSTR1:
        if (timer)
        {
            break;
        }
        g.menu_built_count--;
        if (g.menu_built_count < 0)
        {
            g.menu_state = SUB_STATE_CLOS1;
        }
        break;
    case SUB_STATE_CLOS1:
        if (timer)
        {
            break;
        }
        if (g.dialogue_source.object_index == NPC_2)
        {
            if ((global.Halloween1_enabled && isVal(g.town_name, "_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru", "_Darunia", "_New_Kasuto", "_Old_Kasuto")) || (!global.Halloween1_enabled && isVal(g.town_name, "_Saria", "_Darunia") && ds_list_find_value(g.dl_RandomOG, 2) < 103))
            {
                var _obj = 40;
                var _ver = 1;
                if (global.Halloween1_enabled)
                {
                    if (irandom(99) >= 65)
                    {
                        _obj = 52;
                        _ver = 1;
                    }
                }
                else if (!(ds_list_find_value(g.dl_RandomOG, 3) & 1))
                {
                    _obj = 52;
                    _ver = 1;
                }
                if (instance_number(_obj) < 6)
                {
                    g.dialogue_source.state = 0;
                    with (GameObject_create(g.dialogue_source.xl, g.dialogue_source.yt, _obj, _ver, -1, global.PI_MOB_BLU))
                    {
                        switch (object_index)
                        {
                            case Ache01:
                                facing_dir = g.dialogue_source.facing_dir;
                                behavior = 3;
                                vspd = 0;
                                hspd = 0;
                                hp = 0;
                                IDLE_Y = ((yt >> 8) << 8) + 64;
                                break;
                            case Bot_A:
                                facing_dir = -sign_(rand() & 1);
                                vspd = INIT_VEL_DEF;
                                hspd = (hspd_jump * facing_dir) & 255;
                                hp = 0;
                                break;
                        }
                        if (is_hostile)
                        {
                            is_hostile = !global.Halloween1_enabled;
                        }
                    }
                }
            }
        }
        if (g.gui_window_can_draw)
        {
            aud_play_sound(get_audio_theme_track("_OpenGUI"));
        }
        g.pc_lock = 0;
        global.pc.in_restore_house = 0;
        if (g.mod_destroy_go_on_death && !is_undefined(g.dialogue_source) && instance_exists(g.dialogue_source) && !g.dialogue_source.state)
        {
            with (g.dialogue_source)
            {
                var _IDX = ds_list_find_index(g.go_mgr.dl_gob2, id);
                if (_IDX != -1)
                {
                    ds_list_delete(g.go_mgr.dl_gob2, _IDX);
                }
            }
        }
        g.dialogue_source = -4;
        dialogue = dialogue_DEF;
        g.menu_built_count = 0;
        g.menu_state = 0;
        g.gui_state = g.gui_state_NONE;
        break;
}
if (g.menu_built_count > -1)
{
    canDrawSections = g.menu_built_count;
}
if (g.menu_built_count > -1)
{
    cnt_draw_rows = g.menu_built_count << 1;
}
