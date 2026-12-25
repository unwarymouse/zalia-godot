var _EXITING_RM = is_exiting_rm();
var _EXITING_OW = is_exiting_ow();
var _EXITING_RM_ENC = _EXITING_RM && rm_get_encounter_types(rm_name);
if (room == rmB_NextLife)
{
    switch (coming_from)
    {
        case coming_from_FILE:
            f.reen = f.reen_new_run;
            break;
        case coming_from_CONT:
            f.reen = get_continue_reen();
            break;
        case coming_from_DEAD:
            var _datakey = val(ds_map_find_value(dm_room_history, "_Last_RmA_Datakey"), "undefined");
            f.reen = val(ds_map_find_value(dm_room_history, _datakey + "_reen"), f.reen);
            break;
    }
}
else if (_EXITING_RM)
{
    f.reen = exit_leave.goToExitName;
}
else if (_EXITING_OW)
{
    var _datakey = hex_str(global.OVERWORLD.exit_owrc) + hex_str(global.OVERWORLD.pc_dir) + "_Exit";
    f.reen = val(ds_map_find_value(global.OVERWORLD.dm, _datakey), "_WestA_0000");
    f.reen = val(ds_map_find_value(f.dm_rando, _datakey), f.reen);
}
else
{
    f.reen = "_WestA_0000";
}
var _GOING_TO_OW = area_is_ow(f.reen);
if (_GOING_TO_OW && _EXITING_RM_ENC)
{
    f.reen = "_OvrwA_" + hex_str(global.OVERWORLD.pcrc);
}
with (global.OVERWORLD)
{
    if (_EXITING_OW && !is_undefined(enc_reen) && is_undefined(ds_map_find_value(dm, hex_str(pcrc) + "NO_ENCOUNTER")))
    {
        f.reen = enc_reen;
    }
}
if (_EXITING_RM)
{
    var _num = val(ds_map_find_value(dm_exit_leave_history, "_Counter")) + 1;
    ds_map_set(dm_exit_leave_history, "_Counter", _num);
    ds_map_set(dm_exit_leave_history, hex_str(_num) + "_Exit" + "_Name", exit_leave.exitName);
    var _datakey = rm_name + "_Exit" + "_Sequence";
    var _COUNT1 = val(ds_map_find_value(dm_rm, _datakey + "_Count"));
    if (_COUNT1 && _COUNT1 <= _num)
    {
        _num -= _COUNT1;
        for (var _i = 1; _i <= _COUNT1; _i++)
        {
            var _exit_name1 = ds_map_find_value(dm_rm, _datakey + hex_str(_i));
            var _exit_name2 = ds_map_find_value(dm_exit_leave_history, hex_str(_num + _i) + "_Exit" + "_Name");
            if (is_undefined(_exit_name1) || is_undefined(_exit_name2) || _exit_name1 != _exit_name2)
            {
                break;
            }
            if (_i == _COUNT1)
            {
                f.reen = val(ds_map_find_value(dm_rm, _datakey + "_Complete" + "_Exit" + "_Name"), f.reen);
                aud_play_sound(get_audio_theme_track("_Secret"));
            }
        }
    }
}
if (_GOING_TO_OW && _EXITING_RM && !_EXITING_RM_ENC)
{
    with (global.OVERWORLD)
    {
        var _DEFAULT = val(ds_map_find_value(dm, "_OWRC_North_Palace01"), 32896);
        var _datakey = g.exit_leave.exitName;
        pcrc = val(ds_map_find_value(g.dm_rm, _datakey + "_OWRC"), _DEFAULT);
        pcrc = val(ds_map_find_value(f.dm_rando, _datakey + "_OWRC"), pcrc);
        pc_ow_x = ((pcrc >> 0) & 255) << SHIFT;
        pc_ow_y = ((pcrc >> 8) & 255) << SHIFT;
        pc_ow_x += (T_SIZE >> 1);
        pc_ow_y += (T_SIZE >> 1);
        var _DIR = val(ds_map_find_value(g.dm_rm, _datakey + "_ow_dir"), 1);
        if (_DIR != 15)
        {
            pc_dir = _DIR;
        }
    }
}
var _RM_NAME = string_copy(f.reen, 1, string_length("_WestA_") + 2);
if (!_GOING_TO_OW && _RM_NAME == rm_name && exit_leave && exit_leave.exit_type & EXIT_BIT_WARP1 && f.reen != "_WestA_0000")
{
    exit_leave = -4;
    exit_leave_pending = -4;
    ChangeRoom_timer = 0;
    with (Exit)
    {
        if (exitName == f.reen)
        {
            g.exit_enter = id;
            break;
        }
    }
    PC_reset_to_spawn(0);
}
else
{
    var _ROOM, _VIEW_W, _VIEW_H;
    if (_GOING_TO_OW)
    {
        _ROOM = 8;
        _VIEW_W = g.VIEW_W;
        _VIEW_H = g.VIEW_H;
    }
    else
    {
        _ROOM = rmA_ACTION;
        _VIEW_W = rm_get_wh(_RM_NAME, 0);
        _VIEW_H = rm_get_wh(_RM_NAME, 1);
    }
    room_goto_(_ROOM, _VIEW_W, _VIEW_H);
    if (g.exit_leave != -4)
    {
        show_debug_message("update_change_room_1a().  g.exit_leave.exitName '" + string(val(g.exit_leave.exitName)) + "', room_goto(" + _RM_NAME + ")" + ",  f.reen: '" + f.reen + "'" + ", _GOING_TO_OW=" + string(_GOING_TO_OW));
    }
    else
    {
        show_debug_message("update_change_room_1a().  g.exit_leave==noone, room_goto(" + _RM_NAME + ")" + ",  f.reen: '" + f.reen + "'" + ", _GOING_TO_OW=" + string(_GOING_TO_OW));
    }
}
