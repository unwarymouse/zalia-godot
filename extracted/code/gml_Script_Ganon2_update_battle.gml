if (Crystal_timer)
{
    Crystal_timer--;
}
if (hp)
{
    var _MIN = 32;
    var _MAX = 72;
    hspd = _MIN;
    hspd += ((_MAX - _MIN) * ((HP - hp) / HP));
    hspd = round(hspd);
    hspd = clamp(hspd, _MIN, _MAX);
    hspd_sub += hspd;
    if (hspd_sub > 255)
    {
        hspd_sub &= 255;
        set_xy(id, x - 1, y);
        GO_update_cs();
        var _tiles_removed = 0;
        var _i = (hh >> 3) - 1;
        while (_i >= 0)
        {
            var _x = xl;
            var _y = yt + 4 + (_i << 3);
            if (collide_solid_grid(_x + 1, _y))
            {
                _tiles_removed = 1;
                _x = (_x >> 3) << 3;
                _y = (_y >> 3) << 3;
                var _DEPTH = DEPTH_WALL;
                if (!tile_layer_find(_DEPTH, _x, _y))
                {
                    _DEPTH = DEPTH_BREAK;
                }
                tile_change_1a(_DEPTH, _x, _y, 0, 0, 0);
                with (SpStA)
                {
                    if (!behavior && rectInRect(_x, _y, 1, 1, (xl >> 3) << 3, (yt >> 3) << 3, 16, 16))
                    {
                        behavior = BVR_STBD;
                        break;
                    }
                }
            }
            _i--;
        }
        if (_tiles_removed)
        {
            g.ScreenShake_timer = 8;
            g.ScreenShake_strength_x = 1;
            g.ScreenShake_strength_y = 1;
            aud_play_combo1(7);
        }
    }
}
GO_update_cam_vars();
GO_update_cs();
update_body_hb_1a();
Ganon2_update_1();
switch (Crystal_fade_state)
{
    case 0:
        Crystal_can_draw = 1;
        if (Crystal_timer)
        {
            break;
        }
        if (!hp)
        {
            break;
        }
        Crystal_can_draw = 0;
        Crystal_timer = DURATION1;
        Crystal_fade_state = 2;
        break;
    case 1:
        Crystal_can_draw = !!(g.counter1 & Fade_TIMING);
        if (Crystal_timer)
        {
            break;
        }
        Crystal_can_draw = 1;
        Crystal_fade_state = 0;
        if (Crystal_position)
        {
            Crystal_timer = DURATION5 + (irandom(2) << 4) + 5;
        }
        else
        {
            Crystal_timer = DURATION4 + (irandom(16) * sign_(irandom(1)));
        }
        if (Crystal_position)
        {
            timer2 = DURATION7;
        }
        break;
    case 2:
        Crystal_can_draw = !!(g.counter1 & Fade_TIMING);
        if (Crystal_timer)
        {
            break;
        }
        Crystal_can_draw = 0;
        Crystal_fade_state = 1;
        if (Crystal_position)
        {
            Crystal_position = 0;
            Crystal_timer = DURATION4 - irandom(16);
        }
        else
        {
            Crystal_position = choose(1, 2, 3);
            Crystal_timer = DURATION4;
        }
        break;
}
if (hp)
{
    var _Crystal_X = x + ds_grid_get(dg_Positions, Crystal_position, 0);
    var _Crystal_Y = y + ds_grid_get(dg_Positions, Crystal_position, 1);
    if (Crystal_position && !Crystal_fade_state)
    {
        var _OBJ = ds_grid_get(dg_Positions, Crystal_position, 4);
        var _TIMING;
        if (isVal(_OBJ, 233, 243, 248))
        {
            _TIMING = 64;
        }
        else
        {
            _TIMING = 128;
        }
        if (!(Crystal_timer & (_TIMING - 1)))
        {
            projectile = _OBJ;
            projectile_ver = 1 + (projectile == 250);
            var _pi = -1;
            if (projectile == 250)
            {
                _pi = EnergyBall_PI;
            }
            var _x = _Crystal_X;
            var _y = _Crystal_Y;
            with (GOC1_create(_x, _y, -1, projectile, projectile_ver, -1, _pi))
            {
                switch (object_index)
                {
                    case SpikeBall1:
                        hspd = -HSPD1 & 255;
                        vspd = (VSPD1 * sign_(irandom(1))) & 255;
                        break;
                    case Bullet1:
                        hspd = 224;
                        vspd = 0;
                        break;
                    case Flame2:
                        hspd = 224;
                        vspd = 252;
                        break;
                    case SwordBeam:
                        hspd = 224;
                        vspd = 0;
                        _y = other.GROUND_Y - 11 - (irandom(1) << 4);
                        break;
                    case Rock1:
                        hspd = 224;
                        vspd = 0;
                        break;
                }
                _x = other.xl - (abs8b(hspd) >> 4) - max(1, ww_ >> 2);
                set_xy(id, _x, _y);
                set_hspd_dir();
                hspd_dir_spawn = hspd_dir;
                set_vspd_dir();
                vspd_dir_spawn = vspd_dir;
                update_draw_xy();
                update_body_hb_1a();
            }
        }
    }
    if (!timer2)
    {
        if (Crystal_position && !Crystal_fade_state && f.hp && global.pc.SwordHB_collidable && global.pc.attack_bits & 3 && collide_pc_sword(_Crystal_X - 2, _Crystal_Y - 3, 4, 6))
        {
            if (!(cs & 32))
            {
                cs |= 32;
                g.control1_timer = global.pc.Pushback_DURATION;
                if (!(global.pc.cs & 2))
                {
                    global.pc.hspd = 252;
                }
                aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                hp--;
                if (hp)
                {
                    stun_timer = STUN_DURATION1;
                    Crystal_fade_state = 2;
                    Crystal_timer = DURATION2;
                }
                else
                {
                    ds_map_set(f.dm_quests, Defeated_DATAKEY, val(ds_map_find_value(f.dm_quests, Defeated_DATAKEY)) + 1);
                    aud_play_sound(get_audio_theme_track("_EnemyDeath"), 0, 0, 0.7);
                    audio_group_stop_all(1);
                    Audio.can_play_mus_rm_body = 0;
                    Audio.can_play_boss_music = 0;
                    Crystal_position = 0;
                    Crystal_fade_state = 0;
                    Crystal_timer = DURATION1;
                    timer2 = EXPLOSION_DUR3;
                    timer2 += 48;
                    timer2 += 48;
                    stun_timer = timer2 - (EXPLOSION_DUR3 - 16);
                    stun_timer += 8;
                    timer = 0;
                    sub_state = sub_state_POST_BATTLE1;
                    exit;
                }
            }
        }
        else
        {
            cs &= -33;
        }
    }
}
if (hp)
{
    with (global.pc)
    {
        var _AMT = 1;
        if (rectInRect(other.xl - _AMT, other.yt, other.ww + (_AMT << 1), other.hh, csLft1X, csLft1Y, csRgt1X - csLft1X, csLft2Y - csLft1Y))
        {
            var _X = csLft1X - _AMT;
            if (collide_solid_grid(_X, csLft1Y) || collide_solid_grid(_X, csLft2Y))
            {
                if (_X < other.LEFT_WALL_XR || !iframes_timer)
                {
                    var _DAMAGE = get_stat_max("_Heart");
                    if (_X >= other.LEFT_WALL_XR)
                    {
                        _DAMAGE = _DAMAGE >> 1;
                    }
                    PC_take_damage(other.id, _DAMAGE);
                }
            }
        }
    }
}
