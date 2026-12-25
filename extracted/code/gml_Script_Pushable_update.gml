if (state != state_NORMAL)
{
    exit;
}
switch (ver)
{
    case 1:
        break;
    case 2:
        if (!is_undefined(dk_spawn))
        {
            ds_map_set(f.dm_quests, dk_spawn + "_XL", (xl >> 3) << 3);
            ds_map_set(f.dm_quests, dk_spawn + "_YT", yt);
        }
        if (yt >= Y_DESPAWN)
        {
            instance_destroy();
        }
        break;
    case 3:
        if (!is_undefined(dk_spawn))
        {
            ds_map_set(f.dm_quests, dk_spawn + "_XL", (xl >> 3) << 3);
            ds_map_set(f.dm_quests, dk_spawn + "_YT", yt);
        }
        break;
}
var _DEBUG1 = 0 && x < 256 && !(g.counter0 & 127);
if (_DEBUG1)
{
    _str = " BodyHB_xl $" + hex_str(BodyHB_xl) + ", BodyHB_yt $" + hex_str(BodyHB_yt);
    _str += (", BodyHB_xoff: " + string(BodyHB_xoff) + ", BodyHB_yoff: " + string(BodyHB_yoff));
    _str += (", BodyHB_w $" + hex_str(BodyHB_w) + ", BodyHB_h $" + hex_str(BodyHB_h));
    sdm("");
    sdm(_str);
}
update_EF11();
can_draw_self = 1;
GO_update_cam_vars();
GO_update_cs();
update_body_hb_3a();
if (moving_dir)
{
    push_counter = 0;
}
hspd = 0;
if (_DEBUG1)
{
    _str = " BodyHB_xl $" + hex_str(BodyHB_xl) + ", BodyHB_yt $" + hex_str(BodyHB_yt);
    _str += (", BodyHB_xoff: " + string(BodyHB_xoff) + ", BodyHB_yoff: " + string(BodyHB_yoff));
    _str += (", BodyHB_w $" + hex_str(BodyHB_w) + ", BodyHB_h $" + hex_str(BodyHB_h));
    sdm("");
    sdm(_str);
}
switch (ver)
{
    case 1:
        break;
    case 2:
        break;
    case 3:
        if (!is_undefined(dk_spawn))
        {
            if (!rectInRect(xl, yt, ww, hh, 0, 0, g.rm_w, g.rm_h) || !rectInRect(xl, yt, ww, hh, viewXL(), viewYT(), viewW(), viewH()))
            {
                var _EXIT = collideRect(xl, yt, ww, hh, 294);
                if (_EXIT && _EXIT.open && (_EXIT.exit_type & g.EXIT_TYPE_STANDARD) == g.EXIT_TYPE_STANDARD && (_EXIT.exitNum >> 4) & 15)
                {
                    if (!((_EXIT.exitNum >> 4) & 8) || moving_dir & 8)
                    {
                        if ((_EXIT.exitNum >> 4) & 4)
                        {
                            ds_map_set(f.dm_quests, dk_spawn + "_Rm", _EXIT.goToRoom);
                            ds_map_set(f.dm_quests, dk_spawn + "_XL", (xl >> 3) << 3);
                            ds_map_set(f.dm_quests, dk_spawn + "_YT", -hh);
                            ds_map_set(g.dm_spawn, dk_spawn + "_Spawn_Permission", 1);
                            sdm("Pushable " + dk_spawn + " moved to scene '" + _EXIT.goToRoom + "', " + "XL $" + hex_str(ds_map_find_value(f.dm_quests, dk_spawn + "_XL")) + " YT $" + hex_str(ds_map_find_value(f.dm_quests, dk_spawn + "_YT")));
                            instance_destroy();
                            exit;
                        }
                    }
                }
            }
        }
        break;
}
if (!(cs & 4) && !(x & 7) && moving_dir != 4)
{
    moving_dir = 4;
}
if (moving_dir == 4)
{
    vspd = min(abs8b(vspd), VSPD_MAX) * byte_dir(vspd);
    vspd &= 255;
    updateY();
    GO_update_cs();
    if (cs & 4)
    {
        if (cs_btm_inst)
        {
            destroy_Pushable(id, 1);
        }
        else
        {
            solid_clip_correction(0);
        }
        moving_dir = 0;
        vspd = 0;
        home_xl = xl;
        aud_play_sound(get_audio_theme_track("_BlockBreak"));
    }
    else
    {
        update_body_hb_3a();
        with (Enemy)
        {
            update_body_hb_1a();
            if (max(yb - 8, y) >= other.yb && state == state_NORMAL && !stun_timer && hp && body_collide_body(other.id, id))
            {
                damage_gob(id, hp, 0);
            }
        }
        if (yb < global.pc.csLft2Y)
        {
            var _DIST = 2;
            if (rectInRect(BodyHB_xl + _DIST, BodyHB_yt + _DIST, BodyHB_w - (_DIST << 1), BodyHB_h - (_DIST << 1), global.pc.csLft1X, global.pc.csLft1Y, global.pc.csRgt1X - global.pc.csLft1X, global.pc.csLft2Y - global.pc.csLft1Y))
            {
                destroy_Pushable(id, 1);
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
                enemy_collide_pc_body();
            }
        }
    }
    exit;
}
if (!(x & 7) && moving_dir & 3)
{
    var _C1 = cs & (moving_dir & 3);
    if (!_C1)
    {
        var _X = x + ((ww_ + 1) * bit_dir(moving_dir));
        var _i = (hh >> 3) - 1;
        while (_i >= 0)
        {
            var _y = yt + (_i << 3) + 4;
            if (collide_solid_inst(_X, _y) || collide_solid_grid(_X, _y))
            {
                _C1 = 1;
                break;
            }
            _i--;
        }
    }
    if (_C1)
    {
        moving_dir = 0;
        home_xl = xl;
        exit;
    }
}
if (moving_dir & 3)
{
    hspd = (HSPD1 * bit_dir(moving_dir)) & 255;
    var _X_PREV = x;
    updateX();
    aud_play_fire(1);
    if (!audio_is_playing(get_audio_theme_track("_ElevatorMove")))
    {
        aud_play_sound(get_audio_theme_track("_ElevatorMove"));
    }
    var _DIFF = x - _X_PREV;
    if (_DIFF != 0)
    {
        with (global.pc)
        {
            var _push_pc_dir = 0;
            var _COLLIDE_RGT = 0;
            var _COLLIDE_LFT = 0;
            if (other.moving_dir & 2)
            {
                _COLLIDE_RGT = collideRect(csRgt1X, csRgt1Y, 1, 1, other.id) || collideRect(csRgt2X, csRgt2Y, 1, 1, other.id);
            }
            else
            {
                _COLLIDE_LFT = collideRect(csLft1X, csLft1Y, 1, 1, other.id) || collideRect(csLft2X, csLft2Y, 1, 1, other.id);
            }
            if (_COLLIDE_RGT || _COLLIDE_LFT)
            {
                _push_pc_dir = other.moving_dir;
            }
            if (!_push_pc_dir && cs & 4 && !(cs & other.moving_dir))
            {
                if (collideRect(csBtm1X, csBtm1Y, 1, 1, other.id) || collideRect(csBtm2X, csBtm2Y, 1, 1, other.id))
                {
                    _push_pc_dir = other.moving_dir;
                }
            }
            if (_push_pc_dir)
            {
                set_xy(id, x + _DIFF, y);
                x_change += _DIFF;
            }
        }
    }
    if (abs(xl - home_xl) >= MOVE_DIST1)
    {
        moving_dir = 0;
        home_xl = xl;
    }
    exit;
}
var _qual = -1;
if (cs & 4 && !moving_dir && f.items & 128 && !global.pc.ogr && !Input.Down_held && Input.heldH)
{
    var _colliding_sides = 0;
    if (Input.Right_held)
    {
        if (global.pc.x <= x)
        {
            var _C1 = collideRect(global.pc.csRgt1X, global.pc.csRgt1Y, 1, 1, id);
            var _C2 = collideRect(global.pc.csRgt2X, global.pc.csRgt2Y, 1, 1, id);
            if (_C1 || _C2)
            {
                if ((_C1 || !(collide_solid_grid(global.pc.csRgt1X, global.pc.csRgt1Y) & 1)) && (_C2 || !(collide_solid_grid(global.pc.csRgt2X, global.pc.csRgt2Y) & 1)))
                {
                    var _x = xr + 1;
                    var _i = (hh >> 3) - 1;
                    while (_i >= 0)
                    {
                        var _y = yt + (_i << 3) + 4;
                        if (collide_solid_grid(_x, _y) || collide_solid_inst(_x, _y))
                        {
                            _colliding_sides |= 1;
                            break;
                        }
                        _i--;
                    }
                    if (!(_colliding_sides & 1))
                    {
                        _qual = 1;
                    }
                }
            }
        }
    }
    else if (Input.Left_held)
    {
        if (global.pc.x >= x)
        {
            var _C1 = collideRect(global.pc.csLft1X, global.pc.csLft1Y, 1, 1, id);
            var _C2 = collideRect(global.pc.csLft2X, global.pc.csLft2Y, 1, 1, id);
            if (_C1 || _C2)
            {
                if ((_C1 || !(collide_solid_grid(global.pc.csLft1X, global.pc.csLft1Y) & 1)) && (_C2 || !(collide_solid_grid(global.pc.csLft2X, global.pc.csLft2Y) & 1)))
                {
                    var _x = xl - 1;
                    var _i = (hh >> 3) - 1;
                    while (_i >= 0)
                    {
                        var _y = yt + (_i << 3) + 4;
                        if (collide_solid_grid(_x, _y) || collide_solid_inst(_x, _y))
                        {
                            _colliding_sides |= 2;
                            break;
                        }
                        _i--;
                    }
                    if (!(_colliding_sides & 2))
                    {
                        _qual = 1;
                    }
                }
            }
        }
    }
}
push_counter = max(0, push_counter + _qual);
if (push_counter >= PUSH_DUR)
{
    push_counter = 0;
    moving_dir = Input.heldH;
}
if (_DEBUG1)
{
    _str = " BodyHB_xl $" + hex_str(BodyHB_xl) + ", BodyHB_yt $" + hex_str(BodyHB_yt);
    _str += (", BodyHB_xoff: " + string(BodyHB_xoff) + ", BodyHB_yoff: " + string(BodyHB_yoff));
    _str += (", BodyHB_w $" + hex_str(BodyHB_w) + ", BodyHB_h $" + hex_str(BodyHB_h));
    sdm("");
    sdm(_str);
    sdm("");
    sdm("");
}
