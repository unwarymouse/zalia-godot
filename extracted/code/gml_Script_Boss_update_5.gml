if (state != state_NORMAL)
{
    state = state_NORMAL;
    pending_death = 1;
    timer = 255;
    stun_timer = EXPLODE_DELAY1;
}
