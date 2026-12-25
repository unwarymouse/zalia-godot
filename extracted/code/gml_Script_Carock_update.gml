if (!Boss_update_1())
{
    update_EF11();
    can_draw_self = pending_death;
    if (ver == 2 && pending_death)
    {
        Carock_update_2();
    }
    exit;
}
Boss_HPBar_udp();
if (!Boss_update_4())
{
    exit;
}
if (start_timer)
{
    start_timer--;
    exit;
}
Boss_update_5();
behavior = 0;
facing_dir = dir_to_pc(id);
if (ver == 2 && g.mod_CAROCK_ATK_3)
{
    if (sub_state != sub_state_ATTACK_3A || sub_state_timer <= Attack3_CUE4)
    {
        var _i = ds_grid_width(dg_Attack3) - 1;
        while (_i >= 0)
        {
            if (!ds_grid_get(dg_Attack3, _i, 1))
            {
            }
            else
            {
                ds_grid_set_post(dg_Attack3, _i, 1, ds_grid_get(dg_Attack3, _i, 1) - 1);
                if (ds_grid_get(dg_Attack3, _i, 1))
                {
                }
                else
                {
                    with (GOC1_create(ds_grid_get(dg_Attack3, _i, 0) - 4, Attack3_Y - 8, facing_dir, Attack3_PROJECTILE, -1, id))
                    {
                        hspd = 0;
                        vspd = 0;
                    }
                }
            }
            _i--;
        }
    }
}
if (attack_timer)
{
    attack_timer--;
}
if (sub_state_timer)
{
    sub_state_timer--;
}
switch (sub_state)
{
    case sub_state_ATTACK_1A:
        if (sub_state_timer)
        {
            if (sub_state_timer & 1)
            {
                update_EF11();
            }
            break;
        }
        sub_state_timer = DURATION1;
        if (g.mod_Carock_VulnDur)
        {
            sub_state_timer += DURATION6;
        }
        sub_state = sub_state_ATTACK_1B;
        break;
    case sub_state_ATTACK_1B:
        if (sub_state_timer)
        {
            if (sub_state_timer == 8 && !ocs && avail_uidx_goc(32) != -1)
            {
                projectile = projectile_OBJ;
                projectile_ver = projectile_VER;
                var _DIST = 13 + !!facing_dir;
                var _XL = x + (_DIST * facing_dir);
                _XL -= 4;
                var _YT;
                if (!irandom(1) && abs(x - global.pc.x) > 80)
                {
                    _YT = yb - 32;
                }
                else
                {
                    _YT = yb - 16;
                }
                with (GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver, id))
                {
                    if (object_index == SoundWave)
                    {
                        counter = 3 + !facing_dir;
                    }
                }
            }
            behavior = 1;
            GOB_body_collide_pc_body_1a();
            BodyHB_can_draw = 1;
            if (cs & 16)
            {
                enemy_collide_pc_body();
            }
            update_EF11();
            break;
        }
        sub_state_timer = DURATION1;
        sub_state = sub_state_ATTACK_1C;
        break;
    case sub_state_ATTACK_1C:
        if (sub_state_timer)
        {
            if (sub_state_timer & 1)
            {
                update_EF11();
            }
            break;
        }
        sub_state_timer = 0;
        sub_state = sub_state_ATTACK_1D;
        break;
    case sub_state_ATTACK_1D:
        if (sub_state_timer)
        {
            break;
        }
        if (ver == 2 && (g.mod_CAROCK_ATK_2 || g.mod_CAROCK_ATK_3) && !attack_timer && hp < (ds_list_find_value(g.dl_HP, HP_IDX) >> 1))
        {
            if (g.mod_CAROCK_ATK_3 && irandom(1))
            {
                var _count = ds_grid_width(dg_Attack3);
                var _IDX = irandom((_count >> 1) - 1) << 1;
                var _dl_RAND = ds_list_create();
                for (var _i = 0; _i < _count; _i++)
                {
                    ds_grid_set(dg_Attack3, _i, 1, 0);
                    ds_grid_set(dg_Attack3, _i, 2, 0);
                    if (_i < _IDX || _i > (_IDX + 1))
                    {
                        ds_list_add(_dl_RAND, _i);
                    }
                }
                ds_list_shuffle(_dl_RAND);
                _count = ds_list_size(_dl_RAND);
                var _dur = 0;
                for (var _i = 0; _i < _count; _i++)
                {
                    ds_grid_set(dg_Attack3, ds_list_find_value(_dl_RAND, _i), 1, Attack3_DURATION1 + _dur);
                    _dur += (irandom(8) + 4);
                }
                ds_list_destroy(_dl_RAND);
                _dl_RAND = undefined;
                sub_state_timer = Attack3_DURATION0;
                sub_state = sub_state_ATTACK_3A;
                break;
            }
            else
            {
                sub_state_timer = DURATION3;
                sub_state = sub_state_ATTACK_2A;
                break;
            }
        }
        Carock_update_1();
        stun_timer = 0;
        sub_state_timer = DURATION1;
        sub_state = sub_state_ATTACK_1A;
        break;
    case sub_state_ATTACK_2A:
        if (sub_state_timer)
        {
            set_xy(id, arena_x, Attack2_YT + hh_);
            stun_timer = 0;
            if (inRange(sub_state_timer, Attack2_CUE3, Attack2_CUE5))
            {
                if (inRange(sub_state_timer, Attack2_CUE2, Attack2_CUE1) || sub_state_timer & 1)
                {
                    update_EF11();
                }
            }
            if (sub_state_timer <= Attack2_CUE1 && !(sub_state_timer & (Attack2_TIMING - 1)))
            {
                if (wINwAll(Attack2_xl, 8, arena_xl, arena_w) && avail_uidx_goc(32) != -1)
                {
                    with (GOC1_create(Attack2_xl, Attack2_YT, facing_dir, Attack2_PROJECTILE, -1, id))
                    {
                        hspd = 0;
                        vspd = 0;
                        float_tmr = 32;
                        timer -= float_tmr;
                    }
                }
                Attack2_xl += (Attack2_SPACING * -Attack2_dir);
            }
            break;
        }
        Attack2_dir = sign_(irandom(1));
        Carock_set_Attack2x();
        set_xy(id, x, spawn_yt + sprite_index_yoff);
        sub_state_timer = DURATION2;
        sub_state = sub_state_ATTACK_2B;
        break;
    case sub_state_ATTACK_2B:
        if (sub_state_timer)
        {
            break;
        }
        Carock_update_1();
        attack_timer = DURATION7 + irandom(DURATION8);
        sub_state_timer = DURATION1;
        sub_state = sub_state_ATTACK_1A;
        break;
    case sub_state_ATTACK_3A:
        if (sub_state_timer)
        {
            set_xy(id, arena_x, Attack2_YT + hh_);
            stun_timer = 0;
            if (inRange(sub_state_timer, Attack3_CUE0, Attack3_CUE1))
            {
                if (inRange(sub_state_timer, Attack3_CUE2, Attack3_CUE3) || sub_state_timer & 1)
                {
                    update_EF11();
                }
            }
            break;
        }
        set_xlyt(id, xl, spawn_yt);
        sub_state_timer = Attack3_DURATION1;
        sub_state = sub_state_ATTACK_3B;
        break;
    case sub_state_ATTACK_3B:
        if (sub_state_timer)
        {
            break;
        }
        Carock_update_1();
        attack_timer = DURATION7 + irandom(DURATION8);
        sub_state_timer = DURATION1;
        sub_state = sub_state_ATTACK_1A;
        break;
}
