if (is_talking)
{
    if (g.dialogue_source == id)
    {
        if (g.gui_state == g.gui_state_DIALOGUE1 && counter != -1)
        {
            switch (object_index)
            {
                case NPC_4:
                    if (timer_a1)
                    {
                        timer_a1--;
                        if (!timer_a1)
                        {
                            facing_dir = sign_(DOOR_XC - x);
                            counter = -1;
                        }
                    }
                    break;
                case NPC_5:
                    if (!is_undefined(dk_spawn) && quest_is_complete(val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Quest" + "_ID"), "undefined")))
                    {
                        counter = -1;
                    }
                    break;
            }
        }
        hspd = 0;
        if (g.gui_state == g.gui_state_DIALOGUE1)
        {
            global.pc.xScale = sign_(x - global.pc.x);
            update_EF11();
        }
        exit;
    }
    else
    {
        is_talking = 0;
    }
}
if (counter == -1)
{
    facing_dir = sign_(DOOR_XC - x);
    hspd = (hspd_PACE * facing_dir) & 255;
    updateX();
    update_EF11();
    GO_update_cs();
    var _X;
    if (hspd & 128)
    {
        _X = csLft2X;
    }
    else
    {
        _X = csRgt2X;
    }
    if (wINw(_X, 1, DoorHB_XL, DOOR_W))
    {
        counter = 1;
    }
    exit;
}
if (counter && counter < 128)
{
    NPC_update_2();
    var _C0 = counter == 1;
    var _C1 = counter == 16;
    var _C2 = counter == 32;
    var _C3 = counter >= 33 && counter <= 63;
    var _C4 = counter == 64;
    var _C5 = counter == 112;
    var _C6 = counter == 126;
    if (_C0)
    {
        door_draw_state = door_draw_state_CLOSE;
    }
    else if (_C1)
    {
        door_draw_state = door_draw_state_OPEN1;
    }
    else if (_C2)
    {
        door_draw_state = door_draw_state_OPEN2;
    }
    else if (_C5)
    {
        door_draw_state = door_draw_state_OPEN1;
    }
    else if (_C6)
    {
        door_draw_state = door_draw_state_CLOSE;
    }
    if (_C0)
    {
        facing_dir = sign_(DOOR_XC - x);
    }
    if (!_C3)
    {
        hspd = 0;
    }
    if (counter < 64)
    {
        update_EF11();
    }
    if (_C3)
    {
        if (!isVal(sprite_datakey, "_Moa", "_Girubokku") && (counter & 15) == 7)
        {
            set_xy(id, x, y - 4);
        }
        hspd = (hspd_PACE * facing_dir) & 255;
        updateX();
    }
    else if (_C4)
    {
        pc_can_enter = 1;
        if (door_exit_inst)
        {
            door_exit_inst.open = 1;
        }
    }
    else if (_C6)
    {
        counter = 128;
        timer_a1 = 255;
        pc_can_enter = 0;
        if (door_exit_inst)
        {
            door_exit_inst.open = 0;
        }
        exit;
    }
    counter++;
    exit;
}
if (object_index == NPC_5 && counter != 128)
{
    if (in_despawn_dist(id))
    {
        counter = 128;
        timer_a1 = 255;
        exit;
    }
}
if (counter == 128)
{
    if (timer_a1)
    {
        timer_a1--;
    }
    if (!timer_a1 && abs(global.pc.x - x) < 96)
    {
        GO_update_cs();
        if (isVal(sprite_datakey, "_Moa", "_Girubokku"))
        {
            set_xlyt(id, DOOR_XC - ww_, DOOR_YT + 8);
        }
        else
        {
            set_xlyt(id, DOOR_XC - ww_, GROUND_Y - 8 - hh);
        }
        if (object_index == NPC_5)
        {
            facing_dir = dir_to_pc(id);
        }
        hspd = 0;
        door_draw_state = door_draw_state_OPEN1;
        counter++;
    }
    exit;
}
if (counter > 128)
{
    counter++;
    if (counter == 130)
    {
        door_draw_state = door_draw_state_OPEN1;
    }
    else if (counter == 144)
    {
        door_draw_state = door_draw_state_OPEN2;
    }
    else if (counter == 160)
    {
        door_draw_state = door_draw_state_OPEN1;
    }
    else if (counter == 176)
    {
        door_draw_state = door_draw_state_CLOSE;
    }
    if (counter > 176)
    {
        if (counter == 177)
        {
            hspd = (hspd_PACE * facing_dir) & 255;
        }
        updateX();
        if (!(g.counter1 & 15))
        {
            if (isVal(sprite_datakey, "_Moa", "_Girubokku"))
            {
                if (counter > 192)
                {
                    counter = 0;
                }
            }
            else
            {
                var _y = GROUND_Y - hh;
                if (yt < _y)
                {
                    set_xlyt(id, xl, min(yt + 4, _y));
                    if (yt >= _y)
                    {
                        counter = 0;
                    }
                }
            }
        }
    }
    if (counter > 144 || counter == 0)
    {
        update_EF11();
    }
    exit;
}
if (counter == 0)
{
    var _DIFF = x - DOOR_XC;
    var _C1 = abs(_DIFF) >= 40;
    _C1 &= (sign(_DIFF) == facing_dir);
    if (_C1 && !timer_a1)
    {
        timer_a1 = 64;
    }
    if (timer_a1)
    {
        hspd = 0;
    }
    else
    {
        hspd = (hspd_PACE * facing_dir) & 255;
    }
    if (timer_a1)
    {
        timer_a1--;
        if (!timer_a1)
        {
            facing_dir = sign_(DOOR_XC - x);
        }
    }
    updateX();
    update_EF11();
    NPC_update_2();
    exit;
}
