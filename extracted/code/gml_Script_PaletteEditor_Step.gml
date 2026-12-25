CTL = keyboard_check(vk_control);
SHF = keyboard_check(vk_shift);
ALT = keyboard_check(vk_alt);
CTL0 = CTL && !SHF && !ALT;
SHF0 = !CTL && SHF && !ALT;
ALT0 = !CTL && !SHF && ALT;
PP = keyboard_check_pressed(ord("P"));
PH = keyboard_check(ord("P"));
PP0 = !CTL && !SHF && !ALT && PP;
PH0 = !CTL && !SHF && !ALT && PH;
var _EDIT_REQUESTED_PAL = (CTL0 && PP) || (Input.GP_Other6_held && Input.GP_Other4_held && Input.GP_Other2_pressed);
var _EDIT_REQUESTED_BGR = Input.GP_Other5_held && Input.GP_Other3_held && Input.GP_Other2_pressed;
var _Input_COLOR_SELECTED = Input.Jump_pressed || Input.Pause_pressed;
var _Input_ViewOld_HELD = Input.GP_Other2_held;
var _Input_ViewOld_RELS = Input.GP_Other2_released;
var _Input_Randomize_PRES = Input.Attack_pressed;
var _Input_CANCEL = keyboard_check_pressed(vk_backspace) || keyboard_check_pressed(vk_escape) || Input.GP_Other1_pressed;
if (timer)
{
    timer--;
}
if (!timer)
{
    PaletteEditor_Step_1();
}
if (state == state_EDIT1A || state == state_EDIT1B || state == state_BGR_COLOR)
{
    PalView_enabled = 0;
    switch (state)
    {
        case state_EDIT1A:
            color_old = PaletteEditor_get_cursor_color(1);
            break;
        case state_BGR_COLOR:
            color_old = BgrColor_before_edit;
            break;
    }
    color_new = PaletteEditor_get_cursor_color(0);
}
switch (state)
{
    case state_IDLE:
        if (timer)
        {
            break;
        }
        if (g.gui_state == g.gui_state_NONE)
        {
            if (_EDIT_REQUESTED_PAL)
            {
                PaletteEditor_initiate_pal_edit_mode();
                break;
            }
            if (_EDIT_REQUESTED_BGR)
            {
                PaletteEditor_initiate_bgr_edit_mode();
                break;
            }
        }
        break;
    case state_EDIT1A:
        if (timer)
        {
            break;
        }
        if (Input.Pause_pressed)
        {
            ds_list_clear(dl_hist_sess);
            g.gui_state = g.gui_state_NONE;
            timer = DELAY1_DUR;
            state = state_IDLE;
            break;
        }
        if (_Input_CANCEL || _EDIT_REQUESTED_PAL)
        {
            change_pal(pal_before_edit_sess);
            ds_list_clear(dl_hist_sess);
            g.gui_state = g.gui_state_NONE;
            timer = DELAY1_DUR;
            state = state_IDLE;
            break;
        }
        if (_Input_COLOR_SELECTED)
        {
            if (pal_before_edit_sess != p.pal_rm_curr)
            {
                ds_list_add(dl_hist_room, p.pal_rm_curr);
            }
            pal_before_edit_color = p.pal_rm_curr;
            pal_during_edit = p.pal_rm_curr;
            var _idx = ds_list_find_index(ColorGrid_dl_colors, color_old);
            if (_idx != -1)
            {
                ColorGrid_Cursor_clm = _idx % ColorGrid_CLMS;
                ColorGrid_Cursor_row = _idx div ColorGrid_CLMS;
            }
            timer = DELAY2_DUR;
            state = state_EDIT1B;
            break;
        }
        var _Input1_HELD = Input.GP_Other5_held;
        var _Input2_HELD = Input.GP_Other6_held;
        if (_Input_ViewOld_HELD)
        {
            if (_Input1_HELD && _Input2_HELD)
            {
                break;
            }
            if (!_Input1_HELD && !_Input2_HELD)
            {
                var _PI = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
                var _POS = get_pal_col_pos(_PI, string_char_at(global.PAL_BASE_COLOR_ORDER, PalEdit_Cursor_row + 1));
                var _COL1 = string_copy(pal_before_edit_sess, _POS, global.PAL_CHAR_PER_COLOR);
                var _COL2 = string_copy(pal_during_edit, _POS, global.PAL_CHAR_PER_COLOR);
                if (_COL1 != _COL2)
                {
                    change_pal(strReplaceAt(p.pal_rm_new, _POS, string_length(_COL1), _COL1));
                    break;
                }
            }
            if (_Input1_HELD && !_Input2_HELD)
            {
                var _PI = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
                var _POS = get_pal_pos(_PI);
                var _PAL1 = string_copy(pal_before_edit_sess, _POS, global.PAL_CHAR_PER_PAL);
                var _PAL2 = string_copy(pal_during_edit, _POS, global.PAL_CHAR_PER_PAL);
                if (_PAL1 != _PAL2)
                {
                    change_pal(strReplaceAt(p.pal_rm_new, _POS, string_length(_PAL1), _PAL1));
                    break;
                }
            }
            if (_Input2_HELD && !_Input1_HELD)
            {
                if (pal_during_edit != pal_before_edit_sess)
                {
                    change_pal(pal_before_edit_sess);
                    break;
                }
            }
            break;
        }
        else if (_Input_ViewOld_RELS)
        {
            if (pal_during_edit != pal_before_edit_sess)
            {
                change_pal(pal_during_edit);
                break;
            }
        }
        if (_Input_Randomize_PRES)
        {
            if (_Input1_HELD && _Input2_HELD)
            {
                break;
            }
            if (!_Input1_HELD && !_Input2_HELD)
            {
                var _pi = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
                var _color_char = string_char_at(global.PAL_BASE_COLOR_ORDER, PalEdit_Cursor_row + 1);
                var _pos = get_pal_col_pos(_pi, _color_char);
                var _color = get_random_color(1, _color_char);
                pal_during_edit = change_pal(strReplaceAt(pal_during_edit, _pos, global.PAL_CHAR_PER_COLOR, color_str(_color)));
                break;
            }
            if (_Input1_HELD && !_Input2_HELD)
            {
                var _pi = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
                var _pos = get_pal_pos(_pi);
                var _palette = get_random_palette2(-1);
                pal_during_edit = change_pal(strReplaceAt(pal_during_edit, _pos, global.PAL_CHAR_PER_PAL, _palette));
                break;
            }
            if (!_Input1_HELD && _Input2_HELD)
            {
                for (var _i = 0; _i < PalEdit_PAL_COUNT; _i++)
                {
                    var _pi = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(_i + 1) + "_Palette" + "_Index"));
                    var _pos = get_pal_pos(_pi);
                    var _palette = get_random_palette2(-1);
                    pal_during_edit = strReplaceAt(pal_during_edit, _pos, global.PAL_CHAR_PER_PAL, _palette);
                }
                pal_during_edit = change_pal(pal_during_edit);
                break;
            }
            break;
        }
        if (keyboard_check_pressed(ord(PalEdit_ViewColorInfo_KEY)))
        {
            PalEdit_ViewColorInfo_enabled = !PalEdit_ViewColorInfo_enabled;
        }
        PaletteEditor_update_cursor();
        break;
    case state_EDIT1B:
        if (timer)
        {
            break;
        }
        if (!timer)
        {
            if (_Input_ViewOld_HELD)
            {
                if (p.pal_rm_curr != pal_before_edit_color)
                {
                    change_pal(pal_before_edit_color);
                }
                break;
            }
            else if (p.pal_rm_curr != pal_during_edit)
            {
                change_pal(pal_during_edit);
            }
            if (_Input_CANCEL)
            {
                pal_during_edit = change_pal(pal_before_edit_color);
                timer = DELAY1_DUR;
                state = state_EDIT1A;
                break;
            }
            if (_Input_COLOR_SELECTED)
            {
                if (pal_before_edit_color != p.pal_rm_new)
                {
                    ds_list_add(dl_hist_sess, p.pal_rm_new);
                }
                timer = DELAY2_DUR;
                state = state_EDIT1A;
                break;
            }
        }
        PaletteEditor_update_cursor();
        var _color = PaletteEditor_get_cursor_color(0);
        if (_color != PaletteEditor_get_cursor_color(1))
        {
            var _PI = val(ds_map_find_value(PalEdit_dm, "_Palette" + hex_str(PalEdit_Cursor_clm + 1) + "_Palette" + "_Index"));
            var _COLOR_CHAR = string_char_at(global.PAL_BASE_COLOR_ORDER, PalEdit_Cursor_row + 1);
            var _POS = get_pal_col_pos(_PI, _COLOR_CHAR);
            pal_during_edit = change_pal(strReplaceAt(pal_during_edit, _POS, global.PAL_CHAR_PER_COLOR, color_str(_color)));
        }
        break;
    case state_BGR_COLOR:
        if (timer)
        {
            break;
        }
        if (Input.Pause_pressed)
        {
            global.BackgroundColor_scene = PaletteEditor_get_cursor_color(0);
            set_background_color(global.BackgroundColor_scene);
            g.gui_state = g.gui_state_NONE;
            timer = DELAY1_DUR;
            state = state_IDLE;
        }
        if (_Input_CANCEL || _EDIT_REQUESTED_BGR)
        {
            global.BackgroundColor_scene = BgrColor_before_edit;
            set_background_color(global.BackgroundColor_scene);
            g.gui_state = g.gui_state_NONE;
            timer = DELAY1_DUR;
            state = state_IDLE;
            break;
        }
        if (_Input_ViewOld_HELD)
        {
            global.BackgroundColor_scene = BgrColor_before_edit;
            set_background_color(global.BackgroundColor_scene);
            break;
        }
        else if (_Input_Randomize_PRES)
        {
            var _RAND = irandom(99);
            if (_RAND < 10)
            {
                global.BackgroundColor_scene = get_random_color(1, 0);
            }
            else if (_RAND < 40)
            {
                global.BackgroundColor_scene = get_random_color(1, 1);
            }
            else
            {
                global.BackgroundColor_scene = get_random_color(1, 2);
            }
            set_background_color(global.BackgroundColor_scene);
        }
        else if (_Input_COLOR_SELECTED)
        {
            global.BackgroundColor_scene = PaletteEditor_get_cursor_color(0);
            set_background_color(global.BackgroundColor_scene);
            break;
        }
        else
        {
            PaletteEditor_update_cursor();
            global.BackgroundColor_scene = PaletteEditor_get_cursor_color(0);
            set_background_color(global.BackgroundColor_scene);
        }
        break;
}
PaletteEditor_udp();
