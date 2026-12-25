if (landing_timer)
{
    landing_timer--;
    if (!HoldItem_timer)
    {
        PC_set_behavior(behavior_CROUCH);
    }
}
if (g.mod_PCUpdate1)
{
    PC_update_2a();
    PC_update_2b();
}
else if (!inRange(g.tmr_invulnerable, 1, 2) || !(g.timer0 & 1))
{
    PC_update_2a();
    PC_update_2b();
}
update_explored_data();
