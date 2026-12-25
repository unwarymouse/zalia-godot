if (scheduler_resolution_get() != 1)
{
    scheduler_resolution_set(1);
}
global.delta_target = 1 / room_speed;
global.delta_actual = delta_time / 1000000;
global.delta_multiplier = global.delta_actual / global.delta_target;
global.App_frame_count++;
with (Input)
{
    Input_update1();
}
with (Input)
{
    Input_GameTesting();
}
update_game_window_1a();
update_QuestTimer();
if (!can_update_frame())
{
    exit;
}
global.App_frame_count_unpaused++;
global.Room_frame_count++;
counter0 = (counter0 + 1) & 255;
spell_cast_this_frame = 0;
dialogue_started_this_frame = 0;
Audio_update();
with (Input)
{
    Input_update2();
}
if (room_type == "C" && overworld_paused)
{
    if ((Input.GP_Other5_held && Input.GP_Other6_held && Input.GP_Other1_held) || (keyboard_check(vk_control) && keyboard_check(vk_backspace)))
    {
        if (!global.OverworldSoftlock_timer)
        {
            global.OverworldSoftlock_timer = global.OverworldSoftlock_DURATION0;
        }
        else
        {
            global.OverworldSoftlock_timer--;
            if (!global.OverworldSoftlock_timer)
            {
                room_goto_(7);
            }
        }
    }
    else
    {
        global.OverworldSoftlock_timer = 0;
    }
    exit;
}
if (!update_QuitAppMenu() && !update_OptionsMenu())
{
    if (!update_change_room())
    {
        switch (room_type)
        {
            case "A":
                g_Step_A1();
                break;
            case "B":
                g_Step_B1();
                break;
            case "C":
                with (global.OVERWORLD)
                {
                    Overworld_Step();
                }
                break;
        }
        d_l0__oo__0l_b();
        var _GUI_CONDITION = gui_state == gui_state_NONE || gui_state == gui_state_DIALOGUE1 || gui_state == gui_state_DIALOGUE2 || gui_state == gui_state_DIALOGUE3;
        if (_GUI_CONDITION && !global.OVERWORLD.flute_timer)
        {
            update_game_timers();
            update_og_rand();
        }
        if (EnterRoom_SpawnGO_timer)
        {
            EnterRoom_SpawnGO_timer--;
            if (!EnterRoom_SpawnGO_timer)
            {
                go_spawn_enter_room();
            }
        }
        if (room_type == "A" && !EnterRoom_SpawnGO_timer && _GUI_CONDITION)
        {
            g_Step_A2();
        }
    }
    cutscene_update();
}
