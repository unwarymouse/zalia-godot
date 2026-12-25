Boss_HPBar_udp();
if (StunMovement_timer)
{
    StunMovement_timer--;
}
if (Attack1Timeout_timer)
{
    Attack1Timeout_timer--;
}
if (Tell1_timer)
{
    Tell1_timer--;
}
if (SlimeChange_timer)
{
    SlimeChange_timer--;
    if (!SlimeChange_timer)
    {
        SPRITES_idx = !SPRITES_idx;
    }
}
if (BattleState == BattleState_Attack4_JUMP_DELAY)
{
    if (x < arena_x)
    {
        BodyHB_idx = BODY_HB_IDX2;
    }
    else
    {
        BodyHB_idx = BODY_HB_IDX3;
    }
}
else
{
    BodyHB_idx = BODY_HB_IDX1;
}
if (g.spell_cast_this_frame == 128)
{
    StunMovement_timer = StunMovement_DURATION1;
}
if (!StunMovement_timer)
{
    Ganon3_SlimeSpawn_update();
}
Ganon3_update_battle_1a();
var _bodies_colliding = 0;
if (GO_can_collide_this_frame(update_idx))
{
    update_body_hb_1a();
    if (Attack_id == Attack1_ID)
    {
        Ganon3_update_skull_hb();
    }
    if (!stun_timer)
    {
        if (Attack_id == Attack1_ID)
        {
            _bodies_colliding = collide_pc_body(SkullHB_x, SkullHB_y, SkullHB_W, SkullHB_H, SkullHB_R);
        }
        else
        {
            _bodies_colliding = collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r);
        }
    }
}
if (_bodies_colliding)
{
    cs |= 16;
}
else
{
    cs &= -17;
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
switch (BattleState)
{
    case BattleState_Attack1_INIT:
        Attack_id = Attack1_ID;
        if (timer)
        {
            break;
        }
        Skull_hspd = 0;
        Skull_vspd = 0;
        SkullHB_colliding = 0;
        Skull_hit_counter = 0;
        SkullOrbit_passes_x = 0;
        SkullOrbit_passes_y = 0;
        RoarDelay_timer = RoarDelay_DURATION1;
        timer = 0;
        BattleState = BattleState_Attack1_INIT2;
        break;
    case BattleState_Attack1_INIT2:
        Attack_id = Attack1_ID;
        if (timer)
        {
            break;
        }
        if (!Ganon2_update_4())
        {
            if (!StunMovement_timer)
            {
                Ganon_update_xy();
            }
        }
        else if (!SlimeChange_timer)
        {
            Attack1Timeout_timer = Attack1Timeout_DURATION1;
            timer = 0;
            BattleState = BattleState_Attack1_IDLE;
        }
        break;
    case BattleState_Attack1_IDLE:
        Attack_id = Attack1_ID;
        if (timer)
        {
            break;
        }
        if (cs & 32)
        {
            var _hspd = Skull_SPEED2;
            var _vspd = Skull_SPEED2;
            switch (Attack_round)
            {
                case 1:
                    _hspd = Skull_SPEED4;
                    _vspd = Skull_SPEED4;
                    break;
                case 2:
                    _hspd = Skull_SPEED2;
                    _vspd = Skull_SPEED2;
                    break;
                case 3:
                    _hspd = Skull_SPEED2;
                    _vspd = Skull_SPEED2;
                    if (!irandom(3))
                    {
                        if (irandom(1))
                        {
                            _hspd = Skull_SPEED2;
                            _vspd = choose(Skull_SPEED4, Skull_SPEED2);
                        }
                        else
                        {
                            _vspd = Skull_SPEED2;
                            _hspd = choose(Skull_SPEED4, Skull_SPEED2);
                        }
                    }
                    break;
            }
            Skull_hspd = byte(_hspd * sign_(Skull_x <= arena_x));
            Skull_vspd = byte(_vspd * sign_(Skull_y <= viewYC()));
            Attack1Timeout_timer = 0;
            timer = 0;
            BattleState = BattleState_Attack1_EMERGE;
        }
        else if (!Attack1Timeout_timer)
        {
            timer = 0;
            BattleState = BattleState_Attack1_DONE;
        }
        break;
    case BattleState_Attack1_EMERGE:
        Attack_id = Attack1_ID;
        if (timer)
        {
            break;
        }
        SkullClingState = SkullClingState_FREE;
        Ganon3_skull_update_3a();
        Ganon3_skull_update_1a();
        Ganon3_skull_update_2a();
        if (point_distance(x, yb, Skull_x, Skull_y) > Slime_W_)
        {
            Attack1Timeout_timer = Attack1Timeout_DURATION2;
            timer = 0;
            BattleState = BattleState_Attack1;
        }
        break;
    case BattleState_Attack1:
        Attack_id = Attack1_ID;
        SkullClingState = SkullClingState_FREE;
        if (timer)
        {
            break;
        }
        if (!StunMovement_timer)
        {
            var _COLLIDING_SIDES = Ganon3_skull_update_3a();
            Ganon3_skull_update_1a();
            Ganon3_skull_update_2a();
            if (!_COLLIDING_SIDES && Attack_round == 3 && avail_uidx_goc(32) != -1)
            {
                var _val = ds_grid_get(dg_AttackRounds, Attack_round - 1, 1);
                _val = _val <= (ds_grid_get(dg_AttackRounds, Attack_round - 1, 0) >> 1);
                _val = 128 >> _val;
                _val--;
                if (!(g.counter1 & _val))
                {
                    var _XL = (Skull_x - 4) + (6 * byte_dir(Skull_hspd));
                    if (abs(arena_x - Skull_x) < (arena_w >> 2))
                    {
                        _val = sign_(irandom(1));
                    }
                    else
                    {
                        _val = sign_(Skull_x < arena_x);
                    }
                    with (GOC1_create(_XL, Skull_y - 4, _val, projectile, projectile_ver))
                    {
                        GO_depth_init(other.depth + 1);
                        hspd = 16 + (irandom(1) << 3);
                        hspd = (hspd * facing_dir) & 255;
                        vspd = 224 + (irandom(1) << 3);
                    }
                }
            }
        }
        Ganon3_update_skull_hb();
        PC_update_sword_hb();
        if (ds_grid_get(dg_AttackRounds, Attack_round - 1, 1) && global.pc.SwordHB_collidable && global.pc.attack_bits & 15 && collide_pc_sword(SkullHB_x, SkullHB_y, SkullHB_W, SkullHB_H, SkullHB_R))
        {
            if (!(SkullHB_colliding & 32))
            {
                SkullHB_colliding |= 32;
                with (global.pc)
                {
                    g.control1_timer = Pushback_DURATION;
                    if ((xScale && !(cs & 2)) || (!xScale && !(cs & 1)))
                    {
                        hspd = byte(4 * -xScale);
                    }
                    if (attack_bits & 8)
                    {
                        vspd = 0;
                    }
                }
                aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                Attack1Timeout_timer = Attack1Timeout_DURATION2;
                Skull_hit_counter++;
                stun_timer = STUN_DURATION1;
                HPBar_timer = stun_timer;
                if (ds_grid_get(dg_AttackRounds, Attack_round - 1, 1))
                {
                    ds_grid_set_post(dg_AttackRounds, Attack_round - 1, 1, ds_grid_get(dg_AttackRounds, Attack_round - 1, 1) - 1);
                    hp--;
                }
                if (ds_grid_get(dg_AttackRounds, Attack_round - 1, 1))
                {
                    Skull_hspd = byte(abs8b(Skull_hspd) * global.pc.xScale);
                    Skull_vspd = byte(abs8b(Skull_vspd) * sign_(irandom(1)));
                    if (global.pc.attack_bits & 12)
                    {
                        Skull_hspd = byte(abs8b(Skull_hspd) * sign_(irandom(1)));
                        if (global.pc.attack_bits & 4)
                        {
                            Skull_vspd = byte(abs8b(Skull_vspd));
                        }
                        if (global.pc.attack_bits & 8)
                        {
                            Skull_vspd = byte(-abs8b(Skull_vspd));
                        }
                    }
                    if (Attack_round == 3 && !irandom(3) && abs8b(Skull_hspd) < Skull_SPEED2 && abs8b(Skull_vspd) < Skull_SPEED2)
                    {
                        var _hspd = Skull_SPEED2;
                        var _vspd = Skull_SPEED2;
                        if (irandom(1))
                        {
                            _hspd = Skull_SPEED2;
                            _vspd = choose(Skull_SPEED4, Skull_SPEED2);
                        }
                        else
                        {
                            _vspd = Skull_SPEED2;
                            _hspd = choose(Skull_SPEED4, Skull_SPEED2);
                        }
                        Skull_hspd = byte(_hspd * byte_dir(Skull_hspd));
                        Skull_vspd = byte(_vspd * byte_dir(Skull_vspd));
                    }
                }
                else
                {
                    Attack1Timeout_timer = 0;
                }
            }
        }
        else
        {
            SkullHB_colliding &= -33;
        }
        switch (DEV_BattleEnding_current)
        {
            case 1:
                var _qual = 0;
                if (!ds_grid_get(dg_AttackRounds, Attack_round - 1, 1))
                {
                    if (abs(Skull_x - x) >= 96 && Skull_y >= (viewYT() + 96))
                    {
                        _qual = 1;
                    }
                }
                else if (!Attack1Timeout_timer)
                {
                    _qual = 1;
                }
                if (_qual)
                {
                    SkullHB_colliding &= -33;
                    timer = 0;
                    BattleState = BattleState_Attack1_MERGE1;
                }
                break;
            case 2:
                if (!ds_grid_get(dg_AttackRounds, Attack_round - 1, 1) || !Attack1Timeout_timer)
                {
                    SkullHB_colliding &= -33;
                    if (!ds_grid_get(dg_AttackRounds, Attack_round - 1, 1) && Attack_round >= Attack_ROUNDS)
                    {
                        return 1;
                    }
                    else
                    {
                        timer = 0;
                        BattleState = BattleState_Attack1_MERGE1;
                    }
                }
                else if (!RoarCooldown_timer)
                {
                    RoarDelay_timer = 1;
                    RoarCooldown_timer = RoarCooldown_DURATION1 + (irandom(4) << 6);
                    RoarCooldown_timer += RoarDelay_timer;
                }
                break;
        }
        break;
    case BattleState_Attack1_MERGE1:
        Attack_id = Attack1_ID;
        SkullClingState = SkullClingState_FREE;
        RoarDelay_timer = 0;
        if (timer)
        {
            break;
        }
        var _x_TARGET = x;
        var _y_TARGET = viewYT() - SkullAura_H_ - 96;
        Ganon3_update_battle_3a(_x_TARGET, _y_TARGET, Skull_SPEED2, Skull_SPEED2);
        var _x_PREV = Skull_x;
        var _y_PREV = Skull_y;
        Ganon3_skull_update_1a();
        var _x_PASSED = sign(_x_TARGET - _x_PREV) != sign(_x_TARGET - Skull_x);
        var _y_PASSED = sign(_y_TARGET - _y_PREV) != sign(_y_TARGET - Skull_y);
        SkullOrbit_passes_x += _x_PASSED;
        SkullOrbit_passes_y += _y_PASSED;
        if (SkullOrbit_passes_x >= 2)
        {
            Skull_x = _x_TARGET;
            Skull_hspd = 0;
        }
        if (_y_PASSED)
        {
            SkullOrbit_passes_y = 0;
            Skull_hspd = 0;
            Skull_x = _x_TARGET;
            timer = 0;
            BattleState = BattleState_Attack1_MERGE2;
        }
        break;
    case BattleState_Attack1_MERGE2:
        Attack_id = Attack1_ID;
        SkullClingState = SkullClingState_FREE;
        if (timer)
        {
            break;
        }
        var _x_TARGET = x;
        var _y_TARGET = y;
        Ganon3_update_battle_3a(_x_TARGET, _y_TARGET, Skull_SPEED2, Skull_SPEED3);
        var _x_PREV = Skull_x;
        var _y_PREV = Skull_y;
        Ganon3_skull_update_1a();
        var _x_PASSED = sign(_x_TARGET - _x_PREV) != sign(_x_TARGET - Skull_x);
        var _y_PASSED = sign(_y_TARGET - _y_PREV) != sign(_y_TARGET - Skull_y);
        SkullOrbit_passes_x += _x_PASSED;
        SkullOrbit_passes_y += _y_PASSED;
        if (SkullOrbit_passes_x >= 2)
        {
            Skull_x = _x_TARGET;
            Skull_hspd = 0;
        }
        if (SkullOrbit_passes_y >= 1)
        {
            Skull_y = _y_TARGET;
            Skull_vspd = 0;
        }
        if ((Skull_x == _x_TARGET || _x_PASSED) && (Skull_y == _y_TARGET || _y_PASSED))
        {
            SkullClingState = SkullClingState_CLING;
            Skull_x = _x_TARGET;
            Skull_y = _y_TARGET;
            Skull_hspd = 0;
            Skull_vspd = 0;
            if (!ds_grid_get(dg_AttackRounds, Attack_round - 1, 1))
            {
                var _C1 = Attack_round >= Attack_ROUNDS;
                var _C2 = Attack_round >= 2;
                g.ScreenShake_timer = 8 + ((_C2 + _C1) << 2);
                g.ScreenShake_strength_x = 0 + _C1;
                g.ScreenShake_strength_y = 1 + _C2 + _C1;
                if (_C1)
                {
                    hp = 0;
                    stun_timer = STUN_DURATION1;
                    timer = 0;
                    sub_state = sub_state_POST_BATTLE1;
                    break;
                }
            }
            timer2 = 40;
            timer = timer2;
            BattleState = BattleState_Attack1_MERGE3;
        }
        break;
    case BattleState_Attack1_MERGE3:
        Attack_id = Attack1_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_Attack1_DONE;
        break;
    case BattleState_Attack1_DONE:
        Attack_id = Attack1_ID;
        RoarDelay_timer = 0;
        if (timer)
        {
            break;
        }
        if (ds_grid_get(dg_AttackRounds, Attack_round - 1, 1))
        {
            ds_grid_set(dg_AttackRounds, Attack_round - 1, 1, max(ds_grid_get(dg_AttackRounds, Attack_round - 1, 1), ds_grid_get(dg_AttackRounds, Attack_round - 1, 0) >> 1));
            ds_grid_set(dg_AttackRounds, Attack_round - 1, 3, ds_grid_get(dg_AttackRounds, Attack_round - 1, 2) >> 1);
            hp = 0;
            var _i = Attack_round - 1;
            while (_i < Attack_ROUNDS)
            {
                hp += ds_grid_get(dg_AttackRounds, _i, 1);
                _i++;
            }
        }
        else
        {
            Attack_round++;
        }
        SlimeChange_timer = SlimeChange_DUR1;
        timer = 0;
        BattleState = BattleState_DECIDE_ATTACK;
        break;
    case BattleState_Attack2_INIT:
        Attack_id = Attack2_ID;
        if (timer)
        {
            break;
        }
        if (!Ganon2_update_4() && !StunMovement_timer)
        {
            Ganon_update_xy();
        }
        timer = 0;
        BattleState = BattleState_Attack2_INIT2;
        break;
    case BattleState_Attack2_INIT2:
        Attack_id = Attack2_ID;
        if (timer)
        {
            break;
        }
        if (!Ganon2_update_4())
        {
            if (!StunMovement_timer)
            {
                Ganon_update_xy();
            }
        }
        else
        {
            off_ground_reason = 0;
            set_xy(id, x, GROUND_Y - Slime_H_);
            Tell1_timer = Tell1_DURATION1 + 8;
            timer = Tell1_timer - 1;
            BattleState = BattleState_Attack2_TELL;
        }
        break;
    case BattleState_Attack2_TELL:
        Attack_id = Attack2_ID;
        if (timer)
        {
            break;
        }
        timer = 2;
        BattleState = BattleState_Attack2_JUMP;
        break;
    case BattleState_Attack2_JUMP:
        Attack_id = Attack2_ID;
        if (timer == 1)
        {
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
                _HSPD = 64;
            }
            if (_DIST0 < _DIST1)
            {
                _HSPD = 48;
            }
            hspd_dir = sign_(x < global.pc.x);
            hspd = byte(_HSPD * hspd_dir);
            vspd_dir = -1;
            vspd = 48 + (16 * irandom(1));
            vspd = byte(vspd * vspd_dir);
            off_ground_reason = 1;
            Tell1_timer = 0;
        }
        if (StunMovement_timer)
        {
            break;
        }
        var _vspd_PREV = vspd;
        Ganon_update_xy();
        if (timer)
        {
            break;
        }
        if (!Ganon2_update_4() && _vspd_PREV & 128 && vspd < 128 && avail_uidx_goc(32) != -1)
        {
            var _XL = (x - 4) + (6 * byte_dir(hspd));
            with (GOC1_create(_XL, yb - 8, 1, projectile, projectile_ver))
            {
                GO_depth_init(other.depth + 1);
                hspd = 0;
                vspd = 16;
            }
        }
        if (Ganon2_update_4())
        {
            hspd = 0;
            vspd = 0;
            off_ground_reason = 0;
            set_xy(id, x, GROUND_Y - Slime_H_);
            timer2 = 16;
            timer = 16;
            BattleState = BattleState_Attack2_DONE;
        }
        break;
    case BattleState_Attack2_DONE:
        Attack_id = Attack2_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_DECIDE_ATTACK;
        break;
    case BattleState_Attack3_INIT:
        Attack_id = Attack3_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_Attack3_CAST;
        break;
    case BattleState_Attack3_CAST:
        Attack_id = Attack3_ID;
        if (timer)
        {
            break;
        }
        var _DURATION1 = p.SpellFlash_DURATION1 + 1;
        p.Flash_Pal_timer = _DURATION1;
        p.Flash_Bgr_timer2 = _DURATION1;
        p.SpellFlash_GOB_timer = _DURATION1;
        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
        var _DURATION2 = _DURATION1 - 1;
        ProjRain_timer = ProjRain_DURATION1 + _DURATION2;
        ProjRain_cooldown = ProjRain_DURATION2 + _DURATION2;
        timer = _DURATION2;
        BattleState = BattleState_Attack3_DONE;
        break;
    case BattleState_Attack3_DONE:
        Attack_id = Attack3_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_DECIDE_ATTACK;
        break;
    case BattleState_Attack4_INIT:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        hspd_dir = sign_(x >= global.pc.x);
        timer = 0;
        BattleState = BattleState_Attack4_POSITION1;
        break;
    case BattleState_Attack4_POSITION1:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        if (StunMovement_timer)
        {
            break;
        }
        Ganon2_update_6(max(40, global.pc.HSPD_MAX1 + 16), hspd_dir);
        if (Ganon3_update_battle_2a() && !Ganon2_update_4() && inRange(y, GROUND_Y - ww_ - global.pc.hh_, GROUND_Y - ww_ - 1))
        {
            var _X = (arena_w >> 1) - Slime_H_;
            _X *= sign_(x > arena_x);
            _X += arena_x;
            set_xy(id, _X, y);
            hspd = 0;
            vspd = 0;
            Tell1_timer = Tell1_DURATION1;
            timer2 = Tell1_timer;
            timer = timer2;
            BattleState = BattleState_Attack4_JUMP_DELAY;
        }
        break;
    case BattleState_Attack4_JUMP_DELAY:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_Attack4_JUMP;
        break;
    case BattleState_Attack4_JUMP:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        if (StunMovement_timer)
        {
            break;
        }
        if (!hspd)
        {
            Tell1_timer = 0;
            hspd_dir = sign_(x < arena_x);
            hspd = byte(96 * hspd_dir);
            vspd = 0;
            updateX();
            aud_play_sound(Jump_SOUND1);
        }
        else if (!Ganon3_update_battle_2a())
        {
            updateX();
        }
        else
        {
            var _PAD = hh_ - 3;
            set_xy(id, clamp(x, arena_xl + _PAD, arena_xr - _PAD), y);
            hspd_dir = -hspd_dir;
            hspd = byte(24 * hspd_dir);
            vspd = byte(-24);
            Ganon_update_xy();
            timer = 0;
            BattleState = BattleState_Attack4_LAND1;
        }
        break;
    case BattleState_Attack4_LAND1:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        if (!Ganon2_update_4())
        {
            if (!StunMovement_timer)
            {
                Ganon_update_xy();
            }
        }
        else
        {
            set_xy(id, x, GROUND_Y - Slime_H_);
            hspd = 0;
            vspd = 0;
            timer = 0;
            BattleState = BattleState_Attack4_LAND2;
        }
        break;
    case BattleState_Attack4_LAND2:
        Attack_id = Attack4_ID;
        if (timer)
        {
            break;
        }
        timer = 0;
        BattleState = BattleState_DECIDE_ATTACK;
        break;
    case BattleState_DECIDE_ATTACK:
        if (timer)
        {
            break;
        }
        if (Attack_id == Attack1_ID)
        {
            ProjRainCast_count = 0;
        }
        var _X = !!ProjRain_cooldown;
        var _Y = irandom(ds_grid_get(dg_AttackChoices, _X, 0) - 1) + 1;
        Attack_id = ds_grid_get(dg_AttackChoices, _X, _Y);
        if (Attack_id != Attack3_ID && !ProjRain_cooldown && ProjRainCast_count < 2 && !irandom(1 + ProjRainCast_count))
        {
            Attack_id = Attack3_ID;
        }
        switch (Attack_id)
        {
            case Attack2_ID:
                BattleState = BattleState_Attack2_INIT;
                break;
            case Attack3_ID:
                BattleState = BattleState_Attack3_INIT;
                break;
            case Attack4_ID:
                BattleState = BattleState_Attack4_INIT;
                break;
        }
        break;
        ProjRainCast_count += (Attack_id == Attack3_ID);
}
return 0;
