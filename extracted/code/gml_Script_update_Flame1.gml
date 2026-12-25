if (timer >= FADE_CUE2)
{
    aud_play_fire(1);
}
if (timer < FADE_CUE2)
{
    brightness = 0;
}
if (timer)
{
    if (hspd && !(timer & 7))
    {
        if (hspd < 128)
        {
            hspd = (hspd - 1) & 255;
        }
        else
        {
            hspd = (hspd + 1) & 255;
        }
    }
    if (collisionProjCS(0, hh_))
    {
        set_xy(id, x, (y >> 3) << 3);
        vspd = -vspd_adj & 255;
    }
    if (float_tmr)
    {
        float_tmr--;
        vspd = -vspd_adj & 255;
    }
    Projectile_update_3a(despawn_offscreen_hor);
}
else
{
    state = 0;
}
