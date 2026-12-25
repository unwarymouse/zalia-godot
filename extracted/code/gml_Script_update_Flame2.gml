if (Launch_timer)
{
    Launch_timer--;
    hspd = 0;
    vspd = 0;
    aud_play_fire(1);
    if (!Launch_timer)
    {
        hspd = HSPD1;
        vspd = VSPD1;
        vspd_adj = 1;
        aud_play_combo1(19);
    }
}
else if (collisionProjCS(0, hh_))
{
    switch (ver)
    {
        case 1:
            if (counter >= FADE_CUE)
            {
                aud_play_fire(1);
            }
            break;
        case 2:
            break;
    }
    var _Y = y;
    set_xy(id, x, (y >> 3) << 3);
    if (collisionProjCS(0, hh_ - 1))
    {
        if (_Y & 7 || !has_landed)
        {
            set_xy(id, x, y - 8);
        }
    }
    if (vspd < 128 && vspd >= BOUNCE_REQ)
    {
        vspd = VSPD_BOUNCE;
        vspd_sub = 16;
    }
    else
    {
        vspd = -vspd_adj & 255;
    }
    if (!has_landed)
    {
        has_landed = 1;
        if (ver == 1)
        {
            will_slide = !(rand() & 3);
        }
        if (will_slide)
        {
            facing_dir = sign_(xl < (global.pc.xl - 8));
        }
        if (will_slide)
        {
            hspd = (16 * facing_dir) & 255;
        }
        else
        {
            hspd = 0;
        }
        if (will_slide)
        {
            counter = 255;
        }
        else
        {
            counter = 48;
        }
    }
    else if (counter)
    {
        if (!(counter & 7) && hspd)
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
        counter--;
    }
    else
    {
        state = 0;
    }
}
if (state)
{
    Projectile_update_3a(despawn_offscreen_hor);
}
