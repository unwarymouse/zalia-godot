switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_MOVING;
        break;
    case sub_state_MOVING:
        if (timer)
        {
            break;
        }
        if (DIRECTION & 3)
        {
            hspd = byte_to_int(hspd);
            hspd += (acceleration * 2);
            hspd = clamp(hspd, -SPEED1, SPEED1);
            hspd &= 255;
            hspd_impel = sign(acceleration);
        }
        else
        {
            vspd = byte_to_int(vspd);
            vspd += (acceleration * 2);
            vspd = clamp(vspd, -SPEED1, SPEED1);
            vspd &= 255;
            vspd_impel = sign(acceleration);
        }
        if (hspd)
        {
            updateX();
        }
        if (vspd)
        {
            updateY();
        }
        set_xy(id, clamp(x, X_MIN, X_MAX), clamp(y, Y_MIN, Y_MAX));
        timer = 0;
        break;
    case sub_state_DROWNING:
        if (timer)
        {
            break;
        }
        timer = 0;
        break;
}
if (DIRECTION & 3)
{
    if (hspd)
    {
        hspd = abs8b(hspd);
        hspd -= acceleration;
        hspd = clamp(hspd, 0, 127);
        hspd *= sign_(DIRECTION & 1);
        hspd &= 255;
    }
}
else if (vspd)
{
    vspd = abs8b(vspd);
    vspd -= acceleration;
    vspd = clamp(vspd, 0, 127);
    vspd *= sign_(DIRECTION & 4);
    vspd &= 255;
}
switch (ver)
{
    case 1:
        if (!global.pc.is_dead)
        {
            if (pc_is_drowning)
            {
                var _CHANGE = sign_(DIRECTION & 10);
                if (DIRECTION & 3)
                {
                    set_xy(global.pc, global.pc.x + _CHANGE, global.pc.y);
                }
                else
                {
                    set_xy(global.pc, global.pc.x, global.pc.y + _CHANGE);
                }
                var _qual = 0;
                switch (DIRECTION)
                {
                    case 1:
                        _qual = global.pc.x < (x - global.pc.ww_);
                        break;
                    case 2:
                        _qual = global.pc.x > (x + global.pc.ww_);
                        break;
                    case 4:
                        _qual = global.pc.y < (y - global.pc.hh_);
                        break;
                    case 8:
                        _qual = global.pc.y > (y + global.pc.hh_);
                        break;
                }
                if (_qual)
                {
                    global.pc.is_dead = 1;
                }
            }
            else
            {
                var _DIST = 4 << sign(DIRECTION & 12);
                switch (DIRECTION)
                {
                    case 1:
                        pc_is_drowning = (global.pc.xl + _DIST) < x;
                        break;
                    case 2:
                        pc_is_drowning = (global.pc.xr - _DIST) > x;
                        break;
                    case 4:
                        pc_is_drowning = (global.pc.yt + _DIST) < y;
                        break;
                    case 8:
                        pc_is_drowning = (global.pc.yb - _DIST) > y;
                        break;
                }
                if (pc_is_drowning)
                {
                    var _damage = get_stat_max("_Heart");
                    with (global.pc)
                    {
                        adjust_stat(-_damage, 0);
                    }
                    g.pc_lock = 16777215;
                    PC_set_behavior(global.pc.behavior_DAMAGE);
                    global.pc.stun_timer = 16;
                    aud_play_sound(get_audio_theme_track("_PC_Damage"));
                }
            }
        }
        break;
    case 2:
        break;
}
