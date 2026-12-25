if (stun_timer < (EXPLODE_DELAY1 - DURATION5))
{
    set_xy(id, arena_x, Attack2_YT + hh_ + 24);
}
var _LOW = EXPLODE_DELAY1 - DURATION4 - (DURATION4 << 1);
if (stun_timer & 1)
{
    if (stun_timer >= _LOW && stun_timer <= (_LOW + (DURATION4 << 1)))
    {
        can_draw_self = 0;
    }
}
