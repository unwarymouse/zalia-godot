can_draw_self = 1;
var _spr = 0;
if (ReactionAnim_timer & ReactionAnim_TIMING)
{
    _spr = Blooby_SPR_B1;
}
else if (g.counter1 & 8)
{
    _spr = Blooby_SPR_A1;
}
else
{
    _spr = Blooby_SPR_A2;
}
GO_set_sprite(id, _spr);
switch (sub_state)
{
    case sub_state_IDLE:
        palidx_base = palidx_def;
        break;
    case sub_state_COOLDOWN0:
        can_draw_self = g.counter1 & 1;
        if (g.counter1 & 2)
        {
            palidx_base = palidx_def;
        }
        else
        {
            palidx_base = global.PI_GUI2;
        }
        break;
    case sub_state_COOLDOWN1:
        can_draw_self = g.counter1 & 1;
        palidx_base = global.PI_GUI2;
        break;
    case sub_state_COOLDOWN2:
        can_draw_self = g.counter1 & 1;
        if (g.counter1 & 2)
        {
            palidx_base = palidx_def;
        }
        else
        {
            palidx_base = global.PI_GUI2;
        }
        break;
}
