if (timer)
{
    timer--;
}
switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        if (inRange(global.pc.x, Zelda_X - Trigger_DIST, Zelda_X + Trigger_DIST))
        {
            g.pc_lock = PC_LOCK;
            CrumbleGround_state = 1;
            timer = 0;
            sub_state = sub_state_ACTIVE;
        }
        break;
    case sub_state_ACTIVE:
        if (timer)
        {
            break;
        }
        switch (CrumbleGround_state)
        {
            case 1:
                if (global.pc.ogr)
                {
                    break;
                }
                Cutscene_FloorTrap_1_update_1a(1);
                aud_play_combo1(7);
                timer = CrumbleGround1_DUR;
                CrumbleGround_state++;
                break;
            case 2:
                Cutscene_FloorTrap_1_update_1a(2);
                timer = CrumbleGround2_DUR;
                CrumbleGround_state++;
                break;
            case 3:
                CrumbleGround_state = 0;
                timer = 0;
                sub_state = sub_state_DONE;
                break;
        }
        break;
    case sub_state_DONE:
        if (timer)
        {
            break;
        }
        break;
}
