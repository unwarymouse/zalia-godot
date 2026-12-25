if (timer1)
{
    timer1--;
}
if (timer2)
{
    timer2--;
}
switch (sub_state)
{
    case sub_state_RM_ENTER:
        Crystal_can_draw = 1;
        g.pc_lock = PC_LOCK;
        global.pc.xScale = 1;
        if (timer)
        {
            break;
        }
        if (!global.pc.ogr)
        {
            g.pc_lock = 16777215;
            PC_set_behavior(global.pc.behavior_IDLE);
            timer = 192;
            sub_state = sub_state_INTRO1;
        }
        break;
    case sub_state_INTRO1:
        Crystal_can_draw = 1;
        if (timer)
        {
            break;
        }
        timer = DURATION9;
        sub_state = sub_state_INTRO2;
        break;
    case sub_state_INTRO2:
        Crystal_can_draw = 1;
        g.ScreenShake_timer = 16;
        g.ScreenShake_strength_x = 1;
        g.ScreenShake_strength_y = 1;
        var _TIMING = 4;
        if (!(g.counter1 & (_TIMING - 1)) && g.counter1 & _TIMING)
        {
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"), 0, 0, 0.5);
        }
        if (timer)
        {
            break;
        }
        if (!(g.counter1 & (_TIMING - 1)))
        {
            set_xy(id, x - 1, y);
            if (x <= StartBattle_X)
            {
                g.pc_lock = 0;
                g.ScreenShake_timer = 0;
                g.ScreenShake_strength_x = 0;
                g.ScreenShake_strength_y = 0;
                Boss_play_battle_music();
                timer = 0;
                sub_state = sub_state_BATTLE;
            }
        }
        break;
    case sub_state_INTRO3:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_BATTLE:
        Ganon2_update_battle();
        break;
    case sub_state_POST_BATTLE1:
        Crystal_can_draw = 1;
        Ganon2_update_1();
        Ganon2_update_2();
        if (timer)
        {
            break;
        }
        Crystal_can_draw = g.counter1 & Crystal_TIMING1;
        var _DUR1 = EXPLOSION_DUR3;
        if (timer2 == (_DUR1 + 48))
        {
            aud_play_combo1(11);
            despawn_all_goc();
        }
        if (timer2 == (_DUR1 + 4))
        {
            aud_play_sound(get_audio_theme_track("_Boss_Explode"));
        }
        if (timer2 == _DUR1)
        {
            Crystal_sprite_state = 2;
        }
        if (timer2 & 1 && timer2 <= _DUR1 && avail_uidx_goc(32) != -1)
        {
            var _x = x + ds_grid_get(dg_Positions, Crystal_position, 0);
            _x += (irandom(15) - 8);
            _x += 6;
            _x -= 8;
            var _y = y + ds_grid_get(dg_Positions, Crystal_position, 1);
            _y += (irandom(31) - 7);
            _y += -2;
            _y += -6;
            _y -= 8;
            GOC1_create(_x, _y, facing_dir, 249, 1, id);
        }
        if (!timer2)
        {
            stun_timer = 0;
            timer = 0;
            timer += 16;
            sub_state = sub_state_POST_BATTLE2;
        }
        break;
    case sub_state_POST_BATTLE2:
        Crystal_can_draw = g.counter1 & Crystal_TIMING1;
        Ganon2_update_1();
        Ganon2_update_2();
        if (timer)
        {
            break;
        }
        var _PAL = build_pal(p.C_WHT1, p.C_RED3, p.C_BLK1, p.C_BLK1, -2, -2, -2, -2);
        var _LEN = string_length(_PAL);
        var _POS = get_pal_pos(Form3_Skull_PI + 1) - _LEN;
        change_pal(strReplaceAt(p.pal_rm_new, _POS, _LEN, _PAL));
        aud_play_combo1(12);
        stun_timer = 40;
        stun_timer += 16;
        timer2 = EXPLOSION_DUR2;
        timer1 = (timer2 - EXPLOSION_CUE2) + 1;
        timer = 0;
        sub_state = sub_state_EXPLODE_BODY;
        break;
    case sub_state_EXPLODE_BODY:
        Crystal_can_draw = g.counter1 & Crystal_TIMING1;
        Form3_can_draw = 1;
        Form3_sprite_idx = 0;
        Ganon2_update_2();
        if (timer)
        {
            break;
        }
        if (timer2 & 1 && timer2 < EXPLOSION_DUR1)
        {
            var _TIME = 12;
            var _off = -6;
            if (timer2 < _TIME)
            {
                _off += -12;
            }
            var _COUNT = 1 + inRange(timer2, _TIME, 64);
            var _i = _COUNT - 1;
            while (_i >= 0)
            {
                if (avail_uidx_goc(32) == -1)
                {
                    break;
                }
                if (!_i && _COUNT > 1)
                {
                    _off = -((ww_ + _off) div 3);
                }
                var _x = x + (irandom(ww_ + _off) * sign_(irandom(1)));
                var _y = y + (irandom(hh_ + _off) * sign_(irandom(1)));
                _x = clamp(_x, xl + abs(_off), xr - abs(_off));
                _y = clamp(_y, yt + abs(_off), yb - abs(_off));
                _x -= 8;
                _y -= 7;
                GOC1_create(_x, _y, facing_dir, 249, 1, id);
                _i--;
            }
        }
        if (timer1 == 1)
        {
            timer1 = 0;
            var _DURATION = g.BOSS_DEATH_FLASH_CUE;
            p.Flash_Pal_timer = _DURATION;
            p.Flash_Bgr_timer = _DURATION;
            p.SpellFlash_PC_timer = _DURATION;
            aud_play_sound(get_audio_theme_track("_Boss_Explode"));
            g.ScreenShake_timer = max(16, timer2 - 16);
        }
        if (g.ScreenShake_timer)
        {
            var _IN_RANGE = inRange(g.ScreenShake_timer, 8, 64);
            g.ScreenShake_strength_x = 2 + _IN_RANGE;
            g.ScreenShake_strength_y = 1 + _IN_RANGE;
        }
        can_draw_self = 0;
        if (timer2 >= EXPLOSION_CUE6)
        {
            if (timer2 >= EXPLOSION_CUE7 || timer2 & 2)
            {
                update_EF11();
            }
            Ganon2_update_1();
        }
        else
        {
            if (timer2 < (EXPLOSION_CUE6 - 16))
            {
            }
            if (!Crystal_detatched)
            {
                Crystal_detatched = 1;
                Crystal_x = x + ds_grid_get(dg_Positions, Crystal_position, 0);
                Crystal_y = y + ds_grid_get(dg_Positions, Crystal_position, 1);
            }
        }
        if (!timer2)
        {
            can_draw_self = 0;
            timer1 = 48;
            timer = 0;
            sub_state = sub_state_NextForm_FALL;
        }
        break;
    case sub_state_NextForm_FALL:
        can_draw_self = 0;
        Crystal_can_draw = g.counter1 & Crystal_TIMING1;
        Form3_can_draw = 1;
        Form3_sprite_idx = 0;
        if (timer)
        {
            break;
        }
        if (!timer1)
        {
            Ganon2_update_5(y + Crystal_YOFF1);
        }
        vspd_grav = VSPD_GRAV;
        updateY();
        if (Ganon2_update_4())
        {
            vspd_grav = 0;
            set_xy(id, x, GROUND_Y - Slime_H_);
            g.ScreenShake_timer = 8;
            g.ScreenShake_strength_x = 0;
            g.ScreenShake_strength_y = 1;
            timer2 = Form3_DURATION1;
            timer = 0;
            sub_state = sub_state_NextForm_LEAVE1;
        }
        break;
    case sub_state_NextForm_LEAVE1:
        Crystal_can_draw = 1;
        Form3_can_draw = 1;
        Form3_sprite_idx = 0;
        Ganon2_update_5(y + Crystal_YOFF1);
        if (timer)
        {
            break;
        }
        if (timer2)
        {
            break;
        }
        if (Crystal_y >= (y + Crystal_YOFF1))
        {
            Crystal_x = x;
            Crystal_y = y + Crystal_YOFF1;
            timer2 = 8 + Form3_DURATION2 + 8;
            timer = 0;
            sub_state = sub_state_NextForm_LEAVE2;
        }
        break;
    case sub_state_NextForm_LEAVE2:
        Crystal_can_draw = 1;
        Form3_can_draw = 1;
        Form3_sprite_idx = 0;
        if (timer)
        {
            break;
        }
        Crystal_x = x;
        Crystal_y = y + Crystal_YOFF1;
        if (timer2)
        {
            if (timer2 == (8 + Form3_DURATION2))
            {
                aud_play_sound(get_audio_theme_track("_Cast_Spell"));
                aud_play_sound(get_audio_theme_track("_StrikeEnemy"), 0, 0, 0.5);
                timer1 = Form3_DURATION2;
                stun_timer = timer1;
            }
            if (timer1 && !(timer1 & 2))
            {
                Form3_sprite_idx = 1;
            }
        }
        else
        {
            timer = 0;
            sub_state = sub_state_NextForm_LEAVE;
        }
        break;
    case sub_state_NextForm_LEAVE:
        Crystal_can_draw = 1;
        Form3_can_draw = 1;
        Form3_sprite_idx = 0;
        if (timer)
        {
            break;
        }
        Crystal_x = x;
        Crystal_y = y + Crystal_YOFF1;
        vspd_grav = VSPD_GRAV;
        if (Ganon2_update_4())
        {
            off_ground_reason = 0;
            set_xy(id, x, GROUND_Y - Slime_H_);
            vspd = 0;
            if (Ganon2_update_6a(32, 1))
            {
                updateX();
                updateY();
                aud_play_sound(Jump_SOUND1);
            }
        }
        else
        {
            updateX();
            updateY();
        }
        if (Ganon2_update_4() && !rectInView(x - Slime_W_, y - Slime_H_, Slime_W_ << 1, Slime_H_ << 1))
        {
            g.pc_lock = 0;
            timer = 0;
            sub_state = sub_state_DONE;
        }
        break;
    case sub_state_DIALOGUE2:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_DONE:
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        state = 0;
        exit;
        break;
}
if (sub_state < sub_state_EXPLODE_BODY)
{
    Ganon2_update_3();
}
