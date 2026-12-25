if (global.QuestTimer_state)
{
    if (room_type == "A" || room_type == "C" || room == rmB_Death || room == rmB_NextLife)
    {
        if (room_type != "C" || !overworld_paused)
        {
            if (global.QuestTimer_state == 1 && !game_end_state && can_update_frame() && gui_state != gui_state_OPTIONS && gui_state != gui_state_QUIT_APP && gui_state != gui_state_EDIT_PAL && gui_state != gui_state_GEE)
            {
                global.QuestTimer_time += delta_time;
            }
        }
        var _SECONDS = global.QuestTimer_time div 1000000;
        var _MINUTES = _SECONDS div 60;
        var _HOURS = _MINUTES div 60;
        var _val = string(_HOURS);
        global.QuestTimer_text = _val;
        global.QuestTimer_text += ":";
        _val = string(_MINUTES % 60);
        _val = string_repeat("0", 2 - string_length(_val)) + _val;
        global.QuestTimer_text += _val;
        global.QuestTimer_text += ":";
        _val = string(_SECONDS % 60);
        _val = string_repeat("0", 2 - string_length(_val)) + _val;
        global.QuestTimer_text += _val;
        global.QuestTimer_xl = 4;
        global.QuestTimer_yt = global.HUD_YOFF1;
    }
}
if (global.QuestTimer_state && global.QuestTimer_show && gui_state != gui_state_EDIT_PAL && gui_state != gui_state_GEE && !game_end_state)
{
    if (room_type == "A" || room_type == "C" || room == rmB_Death || room == rmB_NextLife)
    {
        global.QuestTimer_can_draw = 1;
    }
}
