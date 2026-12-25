can_draw_self = 1;
if (!behavior)
{
    if (hspd && g.counter1 & 8)
    {
        GO_set_sprite(id, SPR_IDL2);
    }
    else
    {
        GO_set_sprite(id, SPR_IDL1);
    }
}
else if (behavior == 3)
{
    GO_set_sprite(id, SPR_ATK2);
}
else
{
    GO_set_sprite(id, SPR_ATK1);
}
