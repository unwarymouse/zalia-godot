if (g.room_type != "A" || g.gui_state != g.gui_state_PAUSE)
{
    state = STATE_IDLE;
    exit;
}
if (timer)
{
    timer--;
}
var _QUAL_STATE = isVal(state, STATE_AREA, STATE_RM1, STATE_EXIT);
var _xbox_ap = Input.Jump_pressed;
var _xbox_bp = Input.GP_Other1_pressed;
var _xbox_yp = Input.GP_Other2_pressed;
var _xbox_ah = Input.Jump_held;
var _HORZ_QUAL = 0;
var _VERT_QUAL = 0;
if (_QUAL_STATE && !timer && Input.heldHV)
{
    _HORZ_QUAL = gui_tmr_cursor_h();
    _VERT_QUAL = gui_tmr_cursor_v();
}
var _RQST_OPEN_APP = Input.GP_Select_held && Input.GP_Face4_pressed;
var _RQST_STATE_FWRD = _HORZ_QUAL && (Input.Right_pressed || _xbox_ap);
var _RQST_STATE_BWRD = _HORZ_QUAL && (Input.Left_pressed || keyboard_check_pressed(vk_backspace));
_RQST_STATE_BWRD |= (_HORZ_QUAL && _xbox_bp && isVal(state, STATE_RM1, STATE_EXIT));
var _CANCEL = keyboard_check_pressed(vk_escape) || _RQST_OPEN_APP;
_CANCEL |= (_xbox_bp && state == STATE_IDLE);
var _CONFIRM = Input.Pause_held || keyboard_check_pressed(vk_enter);
if (_QUAL_STATE && !timer)
{
    if (_CONFIRM)
    {
        if (ds_list_find_value(dl_area, area_idx) == "_Title_")
        {
            state = STATE_IDLE;
            goto_title_rm();
            exit;
        }
        if (!is_undefined(ds_map_find_value(g.dm_rm, ExitName_goto + "_Num")))
        {
            Dev_RmWarper_update_3a();
            g.exit_leave = Exit_construct("_WestA_0000");
            with (g.exit_leave)
            {
                goToExitName = other.ExitName_goto;
                goToExitNum = string_copy(goToExitName, (string_length("_WestA_") + 2) - 1, 2);
                goToExitNum = str_hex(goToExitNum);
                goToRoom = string_copy(goToExitName, 1, string_length("_WestA_") + 2);
            }
            show_debug_message("area_idx $" + hex_str(area_idx) + ", dl_area[|area_idx] " + ds_list_find_value(dl_area, area_idx) + ", rm_id $" + hex_str(rm_id) + ", ExitID $" + hex_str(ExitID));
            aud_play_sound(SND_OPTION_CONFIRM);
            aud_play_sound(SND_OPTION_SELECT1);
            state = STATE_IDLE;
            exit;
        }
    }
    if (_CANCEL || (_xbox_bp && state == STATE_IDLE))
    {
        aud_play_sound(SND_OPTION_CANCEL);
        aud_play_sound(get_audio_theme_track("_PC_Damage"));
        state = STATE_IDLE;
        exit;
    }
    if (_RQST_STATE_FWRD || _RQST_STATE_BWRD)
    {
        aud_play_sound(SND_OPTION_CHANGE2);
        timer = DUR2;
        var _DIR = sign_(_RQST_STATE_FWRD);
        state += _DIR;
        if (!isVal(state, STATE_AREA, STATE_RM1, STATE_EXIT))
        {
            if (_DIR)
            {
                state = STATE_AREA;
            }
            else
            {
                state = STATE_EXIT;
            }
            var _area = ds_list_find_value(dl_area, area_idx);
            var _rm_name = _area + hex_str(rm_id);
        }
        exit;
    }
    if (_VERT_QUAL)
    {
        var _DIR = sign_(bit_dir(_VERT_QUAL & 12));
        switch (state)
        {
            case STATE_AREA:
                area_idx += AREA_COUNT;
                area_idx += _DIR;
                area_idx %= AREA_COUNT;
                for (var _i = 0; _i < RmID_COUNT; _i++)
                {
                    rm_id = _i;
                    var _area = ds_list_find_value(dl_area, area_idx);
                    var _rm_name = _area + hex_str(rm_id);
                    if (!is_undefined(ds_map_find_value(g.dm_rm, _rm_name + "_Rm" + "_Num" + "_Game")))
                    {
                        Dev_RmWarper_update_1a(_rm_name);
                        if (ds_list_size(dl_Rm_ExitIDs))
                        {
                            ExitID = ds_list_find_value(dl_Rm_ExitIDs, 0);
                        }
                        break;
                    }
                }
                break;
            case STATE_RM1:
                var _diff;
                if (_xbox_ah)
                {
                    _diff = 8 * _DIR;
                }
                else
                {
                    _diff = _DIR;
                }
                var _area = ds_list_find_value(dl_area, area_idx);
                var _rm_name = _area + hex_str(rm_id);
                var _count = val(ds_map_find_value(g.dm_rm, _area + "_Rm" + "_Count"));
                var _num = val(ds_map_find_value(g.dm_rm, _rm_name + "_Rm" + "_Num" + "_Area"));
                _num = (_num + _count) - 1;
                _num = (_num + _diff) % _count;
                _num++;
                rm_id = val(ds_map_find_value(g.dm_rm, _area + "_Rm" + hex_str(_num) + "_ID"), rm_id);
                _rm_name = _area + hex_str(rm_id);
                Dev_RmWarper_update_1a(_rm_name);
                if (ds_list_size(dl_Rm_ExitIDs))
                {
                    ExitID = ds_list_find_value(dl_Rm_ExitIDs, 0);
                }
                break;
            case STATE_EXIT:
                var _diff;
                if (_xbox_ah)
                {
                    _diff = 8 * _DIR;
                }
                else
                {
                    _diff = _DIR;
                }
                ExitID = Dev_RmWarper_update_2a(_diff);
                break;
        }
        if (_DIR)
        {
            aud_play_sound(SND_OPTION_CHANGE_DWN);
        }
        else
        {
            aud_play_sound(SND_OPTION_CHANGE_UP);
        }
    }
}
switch (state)
{
    case STATE_IDLE:
        if (timer)
        {
            break;
        }
        if (_RQST_OPEN_APP && g.room_type == "A" && g.gui_state == g.gui_state_PAUSE && can_update_frame())
        {
            var _SCENE_NAME = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Scene" + "_Name"), g.rm_name);
            var _AREA_NAME = string_copy(_SCENE_NAME, 1, string_length("_WestA_"));
            var _RM_NUM = str_hex(string_copy(_SCENE_NAME, string_length("_WestA_") + 1, 2));
            area_idx = max(0, ds_list_find_index(g.dl_AREA_NAME, _AREA_NAME));
            rm_id = _RM_NUM;
            var _rm_name = ds_list_find_value(dl_area, area_idx) + hex_str(rm_id);
            if (is_undefined(f.reen) || area_is_ow(f.reen))
            {
                with (Exit)
                {
                    other.ExitID = exitNum;
                    break;
                }
            }
            else
            {
                ExitID = str_hex(string_copy(f.reen, string_length(f.reen) - 1, 2));
            }
            exit_idx = bitNum((ExitID >> 4) & 15);
            exit_idx = (exit_idx << 4) | (ExitID & 15);
            Dev_RmWarper_update_1a(_rm_name);
            ExitID = Dev_RmWarper_update_2a(0);
            aud_play_sound(SND_OPEN_APP);
            timer = DUR1;
            state = STATE_AREA;
        }
        break;
    case STATE_AREA:
        if (timer)
        {
            break;
        }
        break;
    case STATE_RM1:
        if (timer)
        {
            break;
        }
        break;
    case STATE_EXIT:
        if (timer)
        {
            break;
        }
        break;
    case STATE_GOTO:
        if (timer)
        {
            break;
        }
        break;
}
