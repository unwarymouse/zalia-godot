can_draw_self = 1;
if (tmr_eye_open)
{
    Head_sprite = 84;
}
else
{
    Head_sprite = 83;
}
if (tmr_tail_forward)
{
    tail_spr = 86;
}
else
{
    tail_spr = 85;
}
if (hspd && !(g.counter1 & 4))
{
    GO_set_sprite(id, SPR_WALK);
}
else
{
    GO_set_sprite(id, SPR_IDLE);
}
