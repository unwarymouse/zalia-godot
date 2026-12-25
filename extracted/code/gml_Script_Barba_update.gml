if (!Boss_update_1())
{
    update_EF11();
    exit;
}
Boss_HPBar_udp();
if (!Boss_update_4())
{
    update_EF11();
    exit;
}
update_EF11();
if (cs & 16)
{
    enemy_collide_pc_body();
}
if (!ocs)
{
    GOB_update_2();
}
Boss_update_5();
facing_dir = dir_to_pc_(id);
if (start_timer)
{
    start_timer--;
    exit;
}
switch (sub_state)
{
    case sub_state_HIDE:
        if (timer)
        {
            break;
        }
        if (Attack1_Tokens)
        {
            Pit_idx = 1 + irandom(ds_grid_width(dg_PITS) - 3);
        }
        else
        {
            Pit_idx = 0 + ((ds_grid_width(dg_PITS) - 1) * irandom(1));
        }
        BounceAttack_y_dir = choose(1, -1);
        var _X = 0;
        if ((ds_grid_get(dg_PITS, Pit_idx, 1) + (ds_grid_get(dg_PITS, Pit_idx, 2) >> 1)) < global.pc.x)
        {
            _X = (ds_grid_get(dg_PITS, Pit_idx, 1) + ds_grid_get(dg_PITS, Pit_idx, 2)) - min(16, ds_grid_get(dg_PITS, Pit_idx, 2) >> 1);
        }
        else
        {
            _X = ds_grid_get(dg_PITS, Pit_idx, 1) + min(16, ds_grid_get(dg_PITS, Pit_idx, 2) >> 1);
        }
        set_xy(id, _X, y);
        sub_state = sub_state_RISE;
        break;
    case sub_state_RISE:
        if ((Attack1_Tokens && y >= Attack1_Y) || (!Attack1_Tokens && yt > (g.rm_h - (Segment_COUNT << 4))))
        {
            set_xy(id, x, y - 3);
        }
        else
        {
            timer = Attack1_DURATION2;
            sub_state = sub_state_ATTACK;
        }
        break;
    case sub_state_ATTACK:
        if (timer)
        {
            if (!pending_death)
            {
                Boss_Roar_update();
            }
            if (!(timer & 1))
            {
                if (timer & 32)
                {
                    set_xy(id, x, y + 1);
                }
                else
                {
                    set_xy(id, x, y - 1);
                }
            }
            if (timer >= Attack1_CUE1 && timer <= ((Attack1_CUE1 + Attack1_DURATION1) - 1) && is_facing_pc(id) && g.counter1 & 1)
            {
                var _DIST1 = abs(x - global.pc.x);
                _DIST1 = max(0, _DIST1 - 16) >> 4;
                var _C1 = g.mod_BARBA_PROJ_BOUNCE && (!Pit_idx || Pit_idx == (Pit_COUNT - 1));
                if ((_DIST1 < ds_grid_width(dg_PROJ_SPEED) || _C1) && avail_uidx_goc(32) != -1)
                {
                    var projectile_ver = projectile_VER;
                    if (_C1)
                    {
                        projectile_ver = 3;
                    }
                    with (GOC1_create(xl, yt, facing_dir, projectile, projectile_ver, id))
                    {
                        if (_C1)
                        {
                            switch (1)
                            {
                                case 1:
                                    var _idx = ds_grid_width(other.dg_PROJ_SPEED) - 3 - irandom(2);
                                    hspd = ds_grid_get(other.dg_PROJ_SPEED, _idx, 0);
                                    vspd = ds_grid_get(other.dg_PROJ_SPEED, _idx, 1);
                                    if (!facing_dir)
                                    {
                                        hspd ^= 255;
                                    }
                                    vspd ^= 255;
                                    break;
                                case 2:
                                    hspd = choose(8, 16);
                                    vspd = choose(12, 20);
                                    vspd ^= 255;
                                    if (!facing_dir)
                                    {
                                        hspd = byte_negate(hspd);
                                    }
                                    break;
                                case 3:
                                    hspd = 13;
                                    vspd = 16;
                                    if (irandom(1))
                                    {
                                        vspd -= 4;
                                    }
                                    if (!facing_dir)
                                    {
                                        hspd = byte_negate(hspd);
                                    }
                                    if (!other.BounceAttack_y_dir)
                                    {
                                        vspd = byte_negate(vspd);
                                    }
                                    break;
                            }
                        }
                        else
                        {
                            hspd = ds_grid_get(other.dg_PROJ_SPEED, _DIST1, 0);
                            vspd = ds_grid_get(other.dg_PROJ_SPEED, _DIST1, 1);
                            if (!facing_dir)
                            {
                                hspd ^= 255;
                            }
                        }
                        hspd = (hspd << 2) & 255;
                        vspd = (vspd << 2) & 255;
                        var _X = other.x + ((other.ww_ + ww_) * facing_dir);
                        _X += ds_list_find_value(other.dl_xoff, 0);
                        var _Y = other.y + 2;
                        set_xy(id, _X, _Y);
                    }
                }
            }
        }
        else
        {
            if (Attack1_Tokens)
            {
                Attack1_Tokens--;
            }
            else if (!Attacks_VER == 3)
            {
                Barba_refresh_Attack1_tokens();
            }
            timer = 128;
            sub_state = sub_state_DECEND;
        }
        break;
    case sub_state_ATTACK3:
        if (Attack3_timer)
        {
            Attack3_timer--;
        }
        if (!Attack3_timer)
        {
            if (Attack3_tokens)
            {
                Attack3_tokens--;
                var _dist1 = g.rm_w;
                var _dist2 = _dist1;
                var _dl_pit_idx = ds_list_create();
                for (_i = 0; _i < Pit_COUNT; _i++)
                {
                    ds_list_add(_dl_pit_idx, _i);
                }
                ds_list_shuffle(_dl_pit_idx);
                var _pit_idx = 0;
                var _pit_idx1 = ds_list_find_value(_dl_pit_idx, 0);
                var _pit_idx2 = ds_list_find_value(_dl_pit_idx, 1);
                var _w = ds_grid_get(dg_PITS, _pit_idx1, 2);
                var _x = ds_grid_get(dg_PITS, _pit_idx1, 1) + (_w >> 1);
                _dist1 = abs(_x - global.pc.x) - (_w >> 1);
                _w = ds_grid_get(dg_PITS, _pit_idx2, 2);
                _x = ds_grid_get(dg_PITS, _pit_idx2, 1) + (_w >> 1);
                _dist2 = abs(_x - global.pc.x) - (_w >> 1);
                if (irandom(3))
                {
                    _pit_idx = _pit_idx1;
                }
                else
                {
                    _pit_idx = _pit_idx2;
                }
                _w = ds_grid_get(dg_PITS, _pit_idx, 2);
                _x = ds_grid_get(dg_PITS, _pit_idx, 1) + (_w >> 1);
                var _xl = _x - 4;
                var _dir = sign_(_x < global.pc.x);
                _xl += (4 * -_dir);
                var _yt = Liquid_YT;
                with (GOC1_create(_xl, _yt, _dir, 239, 2, id))
                {
                    HSPD1 = (14 * facing_dir) & 255;
                    VSPD1 = 212;
                    vspd = 0;
                    hspd = 0;
                }
                ds_list_destroy(_dl_pit_idx);
                _dl_pit_idx = undefined;
            }
            if (Attack3_tokens)
            {
                Attack3_timer = 16;
                Attack3_timer += (8 * (f.quest_num >= 2));
                Attack3_timer += (round_(hp / (HP / 3)) * 2);
                Attack3_timer += irandom(32);
            }
            else
            {
                Barba_refresh_Attack1_tokens();
                timer = Attack1_DURATION3;
                sub_state = sub_state_HIDE;
            }
        }
        break;
    case sub_state_DECEND:
        if (yt < YT_HIDE)
        {
            set_xy(id, x, y + 2);
        }
        else if (Attacks_VER == 3 && !Attack1_Tokens)
        {
            Attack3_tokens = 8;
            Attack3_tokens += (3 * (f.quest_num >= 2));
            Attack3_tokens += (((HP - hp) div (HP / 3)) * 2);
            Attack3_tokens += irandom(round_(Attack3_tokens * 0.25));
            Attack3_timer = 64 + irandom(64);
            timer = 0;
            sub_state = sub_state_ATTACK3;
        }
        else
        {
            timer = Attack1_DURATION3;
            sub_state = sub_state_HIDE;
        }
        break;
}
