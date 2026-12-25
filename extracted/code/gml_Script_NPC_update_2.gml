if (g.DevTools_state)
{
    update_body_hb_1a();
}
if (!Input.Attack_pressed && !Input.Up_held)
{
    exit;
}
if (is_talking)
{
    exit;
}
if (global.pc.state != global.pc.state_NORMAL || global.pc.HoldItem_timer || g.EnterRoom_control_timer)
{
    exit;
}
GOB_body_collide_pc_body_1a();
if (!(cs & 16))
{
    exit;
}
if (object_index == NPC_4 && pc_can_enter)
{
    if (Input.Up_held && g.gui_state == g.gui_state_NONE && !global.pc.ogr && pointInRect(global.pc.cp1X, global.pc.cp1Y, DoorHB_XL, DoorHB_YT, DOOR_W, DOOR_H))
    {
        g.gui_state = g.gui_state_DIALOGUE2;
        g.dialogue_source = id;
        global.pc.in_restore_house = 1;
        g.pc_lock = 16777215;
        is_talking = 1;
        pc_can_enter = 0;
    }
    exit;
}
if (Input.Attack_pressed && counter == 0)
{
    var _qualifies = 0;
    if (object_index == NPC_4 || object_index == NPC_5)
    {
        if (!global.pc.ogr && abs(x - DOOR_XC) >= 20)
        {
            _qualifies = 1;
        }
    }
    else if (is_ver(id, 145, 4) || is_ver(id, 144, 1) || sprite_datakey == "_Ache")
    {
        _qualifies = 1;
    }
    else
    {
        _qualifies = !global.pc.ogr;
    }
    if (_qualifies && g.gui_state != g.gui_state_NONE)
    {
        _qualifies = 0;
        if (g.gui_state == g.gui_state_DIALOGUE1 && g.dialogue_started_this_frame && g.dialogue_source)
        {
            if (object_index == NPC_3 || object_index == NPC_4 || object_index == NPC_5)
            {
                if (g.dialogue_source.object_index == NPC_2 || g.dialogue_source.object_index == NPC_3)
                {
                    if (g.dialogue_source.object_index == NPC_2 || object_index == NPC_4 || object_index == NPC_5)
                    {
                        g.dialogue_source.is_talking = 0;
                        g.dialogue_source.talked_to_count--;
                        _qualifies = 1;
                    }
                }
            }
        }
    }
    if (_qualifies)
    {
        NPC_activate_dialogue();
    }
}
