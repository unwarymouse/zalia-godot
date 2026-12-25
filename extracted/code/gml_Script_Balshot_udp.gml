can_draw_self = 1;
if (stun_timer)
{
    if (stun_timer & 4)
    {
        GO_set_sprite(id, 96);
    }
    else
    {
        GO_set_sprite(id, 95);
    }
}
else if (Shoot_timer < 2 || Shoot_timer >= ((Shoot_cooldown >> 2) * 3))
{
    GO_set_sprite(id, 96);
}
else
{
    GO_set_sprite(id, 95);
}
