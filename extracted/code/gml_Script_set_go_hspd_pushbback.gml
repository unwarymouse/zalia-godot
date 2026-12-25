with (argument0)
{
    if (stun_timer)
    {
        hspd_pushback = (argument1 << 1) & 255;
    }
    else
    {
        hspd_pushback = argument1;
    }
}
