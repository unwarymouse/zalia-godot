var _COLLIDED_SHIELD = byte_dir(hspd) != facing_dir;
if (!_COLLIDED_SHIELD)
{
    if (g.counter1 & 1)
    {
        if (!audio_is_playing(get_audio_theme_track("_Boomerang")))
        {
            aud_play_sound(get_audio_theme_track("_Boomerang"));
        }
        if (vspd)
        {
            vspd = (vspd + -byte_dir(vspd)) & 255;
        }
    }
    if (counter < 128)
    {
        if (!counter)
        {
            if (!isHighAttack)
            {
                vspd = byte(-4);
            }
            else
            {
                vspd = byte(4);
            }
            hspd = (hspd + -facing_dir_spawn) & 255;
            facing_dir = byte_dir(hspd);
            if ((hspd & 63) == 32)
            {
                counter = 255;
            }
        }
        else
        {
            counter--;
        }
    }
}
if (!_COLLIDED_SHIELD)
{
    vspd = (vspd - vspd_adj) & 255;
}
Projectile_update_3a(despawn_offscreen_hor);
if (!_COLLIDED_SHIELD)
{
    if (isVal(counter, 0, 255) && !is_undefined(source_inst) && instance_exists(source_inst) && source_inst.state == source_inst.state_NORMAL)
    {
        update_body_hb_1a();
        can_draw_catch_hb = 1;
        catchX = source_inst.xl + 2;
        catchY = source_inst.yt + 3;
        if (rectInRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, catchX, catchY, CATCH_W, CATCH_H))
        {
            state = 0;
        }
    }
}
