var _damage_floor = 0;
switch (BattleState)
{
    case BattleState_ATTACK1_INIT:
        Attack1_counter++;
        Attack2_counter = 0;
        BattleState = BattleState_ATTACK1_IDLE;
        break;
    case BattleState_ATTACK1_IDLE:
        if (!Ganon1_update_battle_3())
        {
            break;
        }
        if (timer1)
        {
            break;
        }
        var _DIST0 = abs(x - global.pc.x);
        var _DIST1 = ww_ + global.pc.ww_;
        var _DIST2 = _DIST1 + 40;
        var _DIST3 = _DIST1 + 96;
        var _HSPD = 96;
        if (_DIST0 < _DIST3)
        {
            _HSPD = 80;
        }
        if (_DIST0 < _DIST2)
        {
            _HSPD = 48;
        }
        if (_DIST0 < _DIST1)
        {
            _HSPD = 16;
        }
        var _C1 = _DIST0 < _DIST2;
        if (_C1)
        {
            hspd = byte(96 * sign_(x < arena_x));
        }
        else
        {
            hspd = byte(_HSPD * sign_(x < global.pc.x));
        }
        updateX();
        vspd_grav = 2;
        vspd = 208 - vspd_grav;
        updateY();
        off_ground_reason = 1;
        GO_update_cs();
        timer1 = 0;
        if (_C1)
        {
            BattleState = BattleState_ATTACK1_JUMP2;
        }
        else
        {
            BattleState = BattleState_ATTACK1_JUMP1;
        }
        break;
    case BattleState_ATTACK1_JUMP1:
        if (timer1)
        {
            break;
        }
        updateX();
        if (!Ganon1_cs4() && vspd < 128)
        {
            vspd_grav = 3;
        }
        else
        {
            vspd_grav = 0;
        }
        Ganon1_update_battle_1();
        GO_update_cs();
        var _DIFF = x - global.pc.x;
        if (_DIFF == 0 || sign(_DIFF) == sign8b(hspd) || cs & 3 || yt < (viewYT() - (ww - (ww >> 3))))
        {
            hspd = 0;
            vspd = 0;
            vspd_grav = 0;
            set_xy(id, clamp(x, arena_xl + ww_, arena_xr - ww_), y);
            GO_update_cs();
            timer1 = 24;
            BattleState = BattleState_ATTACK1_THOMP;
            break;
        }
        if (vspd & 128 && yb < (Ground_y - global.pc.hh))
        {
            Ganon1_update_battle_2();
        }
        if (!(g.counter1 & 15))
        {
            with (GOC1_create(x - 4, yb - 8, 1, projectile, projectile_ver))
            {
                hspd = 0;
            }
        }
        break;
    case BattleState_ATTACK1_THOMP:
        if (timer1)
        {
            vspd = 0;
            break;
        }
        vspd_grav = 3;
        if (Ganon1_update_battle_1())
        {
            if (vspd >= (TERMINAL_VELOCITY - (TERMINAL_VELOCITY >> 2)))
            {
                aud_play_combo1(15);
                _damage_floor = 1;
                g.ScreenShake_timer = 32;
                g.ScreenShake_strength_y = 1;
            }
            hspd = 0;
            vspd = 0;
            vspd_grav = 0;
            off_ground_reason = 0;
            timer1 = 0;
            BattleState = BattleState_DECIDE_ATTACK;
        }
        break;
    case BattleState_ATTACK1_JUMP2:
        if (timer1)
        {
            break;
        }
        updateX();
        GO_update_cs();
        set_xy(id, clamp(x, arena_xl + ww_, arena_xr - ww_), y);
        vspd_grav = 2;
        if (Ganon1_update_battle_1())
        {
            g.ScreenShake_timer = 16;
            g.ScreenShake_strength_y = 1;
            hspd = 0;
            vspd = 0;
            vspd_grav = 0;
            off_ground_reason = 0;
            timer1 = 0;
            BattleState = BattleState_DECIDE_ATTACK;
        }
        break;
    case BattleState_ATTACK2_INIT:
        Attack1_counter = 0;
        Attack2_counter++;
        Ganon1_update_battle_3();
        hspd = 0;
        hspd_impel = -sign_(x < global.pc.x);
        BattleState = BattleState_ATTACK2_IDLE;
        break;
    case BattleState_ATTACK2_IDLE:
        if (!Ganon1_update_battle_3())
        {
            break;
        }
        if (timer1)
        {
            break;
        }
        timer1 = 40;
        BattleState = BattleState_ATTACK2_TELL;
        break;
    case BattleState_ATTACK2_TELL:
        var _MAX = 32;
        hspd = clamp(byte_to_int(hspd) + hspd_impel, -_MAX, _MAX);
        hspd &= 255;
        set_hspd_dir();
        updateX();
        set_xy(id, clamp(x, arena_xl + ww_, arena_xr - ww_), y);
        GO_update_cs();
        if (timer1)
        {
            break;
        }
        hspd = 0;
        hspd_impel = sign_(x < global.pc.x);
        timer1 = 32;
        BattleState = BattleState_ATTACK2_POSITION;
        break;
    case BattleState_ATTACK2_POSITION:
        if (timer1)
        {
            break;
        }
        var _MAX = 96;
        hspd = clamp(byte_to_int(hspd) + hspd_impel, -_MAX, _MAX);
        hspd &= 255;
        set_hspd_dir();
        updateX();
        GO_update_cs();
        update_body_hb_1a();
        if (cs & 3)
        {
            aud_play_combo1(15);
            g.ScreenShake_timer = 32;
            g.ScreenShake_strength_x = 1;
            hspd = 0;
            set_xy(id, clamp(x, arena_xl + ww_, arena_xr - ww_), y);
            GO_update_cs();
            timer1 = 192 + (irandom(64) * sign_(irandom(1)));
            BattleState = BattleState_ATTACK1_INIT;
        }
        break;
    case BattleState_ATTACK3_IDLE:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK3_POSITION:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK3_RISE:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK3_CROSS:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK3_DECEND:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK4_IDLE:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK4_RISE:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK4_SHOOT:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_ATTACK4_DECEND:
        if (timer1)
        {
            break;
        }
        break;
    case BattleState_DECIDE_ATTACK:
        if (timer1)
        {
            break;
        }
        var _RAND = irandom(99);
        timer1 = 128 + (irandom(64) * sign_(irandom(1)));
        var _C1 = _RAND < 85;
        var _C2 = !global.pc.ogr && global.pc.y < y;
        var _C3 = Attack1_counter >= 3 && !irandom(3);
        if (_C2 || (_C1 && !_C3))
        {
            BattleState = BattleState_ATTACK1_INIT;
            break;
        }
        else
        {
            BattleState = BattleState_ATTACK2_INIT;
            break;
        }
        break;
}
if (Collision_VER == 1)
{
    if (BattleState == BattleState_ATTACK2_TELL || BattleState == BattleState_ATTACK2_POSITION)
    {
        if (!stun_timer && !global.pc.iframes_timer && sign_(global.pc.x > x) == hspd_dir && GO_can_collide_this_frame(update_idx) && hINh(global.pc.csRgt1Y, global.pc.csRgt2Y - global.pc.csRgt1Y, yt, hh) && collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
        {
            PC_take_damage(id);
        }
    }
}
if (_damage_floor || timer2 == 1)
{
    var _will_change = 0;
    var _CHANGE = 0;
    var _COUNT = ds_grid_width(dg_Ground);
    for (var _i = 0; _i < _COUNT; _i++)
    {
        if (!ds_grid_get(dg_Ground, _i, 0))
        {
            continue;
        }
        if (ds_grid_get(dg_Ground, _i, 1))
        {
            ds_grid_set_post(dg_Ground, _i, 1, ds_grid_get(dg_Ground, _i, 1) - 1);
            if (ds_grid_get(dg_Ground, _i, 1) == Ground_HP2)
            {
                ds_grid_set(dg_Ground, _i, 0, 2);
                _will_change = 1;
            }
            if (!ds_grid_get(dg_Ground, _i, 1))
            {
                ds_grid_set(dg_Ground, _i, 0, 1);
                _will_change = 1;
                if ((_i + 1) == _COUNT)
                {
                    var _DATAKEY = get_defeated_dk() + dk_spawn;
                    ds_map_set(f.dm_quests, _DATAKEY, val(ds_map_find_value(f.dm_quests, _DATAKEY)) + 1);
                }
            }
        }
        else if (timer2 == 1)
        {
            ds_grid_set(dg_Ground, _i, 0, 0);
            _will_change = 1;
        }
        if (_will_change)
        {
            var _ROW = (GROUND_Y >> 3) + (_i << 1);
            var _SOLID, _TSRC, _TS;
            switch (ds_grid_get(dg_Ground, _i, 0))
            {
                case 2:
                    _TS = 13;
                    _TSRC = "8E8F9E9F";
                    _SOLID = 1;
                    aud_play_sound(get_audio_theme_track("_BlockBreak"));
                    break;
                case 1:
                    Ground_y = (_ROW + 2) << 3;
                    _TS = 7;
                    _TSRC = "4F4F5F5F";
                    _SOLID = 0;
                    timer2 = 9;
                    aud_play_sound(get_audio_theme_track("_BlockBreak"));
                    break;
                case 0:
                    _TS = 0;
                    _TSRC = "00000000";
                    _SOLID = 0;
                    break;
            }
            if (!_SOLID)
            {
                off_ground_reason = 2;
            }
            var _j = (arena_w >> 4) - 1;
            while (_j >= 0)
            {
                for (var _k = 0; _k < 4; _k++)
                {
                    var _tsrc = str_hex(_TSRC, _k);
                    var _x = ((_j << 1) + (_k & 1)) << 3;
                    _x += arena_xl;
                    var _y = (_ROW + (_k > 1)) << 3;
                    tile_change_1a(Ground_DEPTH, _x, _y, _TS, _tsrc, _SOLID);
                }
                _j--;
            }
        }
        break;
    }
}
