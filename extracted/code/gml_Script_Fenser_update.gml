can_draw_self = 1;
update_EF11();
GOB_body_collide_pc_body_1a();
if (cs & 16)
{
    enemy_collide_pc_body();
}
updateX();
GO_update_cs();
if (counter < Bounce_MAX)
{
    if (cs & 3)
    {
        hspd_dir = -sign_(cs & 1);
        hspd = (abs8b(hspd) * hspd_dir) & 255;
        var _AMT = 0;
        if (cs & 1)
        {
            _AMT = -(csRgt1X & 7) - 1;
        }
        else
        {
            _AMT = -(csLft1X & 7) + 8 + 1;
        }
        set_xy(id, x + _AMT, y);
        aud_play_sound(get_audio_theme_track("_HitShield"));
    }
    var _Y_MAX = viewYB() + 8;
    if (cs & 4 || y >= _Y_MAX)
    {
        timer = 48;
        hspd = (hspd >> 1) | (hspd & 128);
        if (!counter)
        {
            Bounce_vspd = Bounce_VSPD;
        }
        vspd = -Bounce_vspd & 255;
        Bounce_vspd -= 8;
        if (!(cs & 4))
        {
            vspd = 0;
        }
        counter = (counter + 1) & 255;
        if (cs & 4)
        {
            aud_play_sound(get_audio_theme_track("_HitShield"));
            set_xy(id, x, ((csBtm1Y >> 3) << 3) - (csBtm1Y - y));
        }
        else
        {
            if (Rise_done)
            {
                if (global.pc.yt > Rise_YT)
                {
                    Rise_yt = global.pc.yt;
                }
                else
                {
                    Rise_yt = Rise_YT;
                }
            }
            if (!is_from_HelmetHead)
            {
                Rise_yt = Rise_YT;
            }
            Rise_done = 0;
            set_xy(id, x, _Y_MAX);
        }
        if (!(cs & 4) || Bounce_vspd <= 8)
        {
            counter = Bounce_MAX + !(Bounce_MAX & 1);
        }
    }
    updateY();
    vspd = (vspd + 2) & 255;
}
else if (!Rise_done && yt >= Rise_yt)
{
    hspd = 0;
    vspd = 0;
    if (!timer)
    {
        set_xy(id, x, y - 2);
    }
}
else
{
    Rise_done = 1;
    updateY();
    var _DIR = 1;
    if (counter & 1)
    {
        _DIR = -1;
    }
    vspd = (vspd + _DIR) & 255;
    if (vspd == ((24 * _DIR) & 255))
    {
        counter = (counter + 1) & 255;
        if (g.mod_FenserFix1 || !is_from_HelmetHead)
        {
            if (!counter)
            {
                Rise_done = 0;
            }
        }
    }
    if (!g.counter1)
    {
        facing_dir = dir_to_pc(id);
        hspd = (6 * facing_dir) & 255;
    }
    control = (control + 1) & 255;
    if (!(control & 127) && facing_dir == dir_to_pc(id) && avail_uidx_goc(32) != -1)
    {
        var _idx = goDist1();
        if (_idx & 128)
        {
            _idx ^= 255;
        }
        _idx = ((_idx - 20) & 255) >> 4;
        if (_idx < 8)
        {
            with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver, id, global.PI_MOB_BLU))
            {
                vspd = str_hex("161413110F0E0D0B", _idx);
                hspd = str_hex("060A0D0F11121313", _idx);
                if (!facing_dir)
                {
                    hspd ^= 255;
                }
                var _y1 = g.view_yt_og - 8;
                var _y = other.yt - _y1;
                _y += 5;
                var _x = other.xl + 4 + (_y > 255);
                _x += sprite_index_xoff;
                _y &= 255;
                _y = _y1 + _y;
                _y += sprite_index_yoff;
                set_xy(id, _x, _y);
            }
        }
    }
}
if (hspd)
{
    hspd_dir = sign_(hspd < 128);
}
if (vspd)
{
    vspd_dir = sign_(vspd < 128);
}
