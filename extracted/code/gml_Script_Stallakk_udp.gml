can_draw_self = 1;
switch (sub_state)
{
    case sub_state_IDLE1:
        Top_spr = Top_SPR1;
        Btm_spr = Btm_SPR1;
        break;
    case sub_state_IDLE2:
        Top_spr = Top_SPR1;
        if (g.counter1 & 16)
        {
            Btm_spr = Btm_SPR1;
        }
        else if (hspd)
        {
            Btm_spr = Btm_SPR2;
        }
        break;
    case sub_state_ATTACK0:
        Top_spr = Top_SPR1;
        if (g.counter1 & 16)
        {
            Btm_spr = Btm_SPR1;
        }
        else if (hspd)
        {
            Btm_spr = Btm_SPR2;
        }
        break;
    case sub_state_ATTACK:
        Top_spr = Top_SPR2;
        if (g.counter1 & 8)
        {
            Btm_spr = Btm_SPR1;
        }
        else if (hspd)
        {
            Btm_spr = Btm_SPR2;
        }
        break;
}
