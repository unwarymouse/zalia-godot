can_draw_self = 1;
if (sub_state == sub_state_ATTACK_1A)
{
    GO_set_sprite(id, SPRITE_IDLE);
}
else
{
    GO_set_sprite(id, SPRITE_ATTACK);
}
if (g.mod_CAROCK_ATK_2 && sub_state == sub_state_ATTACK_2A)
{
    if (sub_state_timer < (Attack2_CUE1 + 24))
    {
        xScale = Attack2_dir;
        GO_set_sprite(id, SPRITE_IDLE);
    }
    if (sub_state_timer <= Attack2_CUE1)
    {
        xScale = Attack2_dir;
        GO_set_sprite(id, SPRITE_ATTACK);
    }
    if (sub_state_timer < (Attack2_CUE1 - ((Attack2_CUE1 - Attack2_CUE2) div 3)))
    {
        xScale = 1;
        GO_set_sprite(id, SPRITE_FORWARD);
    }
    if (sub_state_timer < (Attack2_CUE2 + ((Attack2_CUE1 - Attack2_CUE2) div 3)))
    {
        xScale = -Attack2_dir;
        GO_set_sprite(id, SPRITE_ATTACK);
    }
    if (sub_state_timer < Attack2_CUE2)
    {
        xScale = -Attack2_dir;
        GO_set_sprite(id, SPRITE_IDLE);
    }
}
if (g.mod_CAROCK_ATK_3 && sub_state == sub_state_ATTACK_3A)
{
    xScale = 1;
    GO_set_sprite(id, SPRITE_FORWARD);
}
if (ver == 2)
{
    if (state == state_EXPLODE || (pending_death && stun_timer < (EXPLODE_DELAY1 - DURATION5)))
    {
        xScale = 1;
        GO_set_sprite(id, SPRITE_FORWARD);
    }
}
