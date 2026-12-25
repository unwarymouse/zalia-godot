Anim_yoff = (g.counter1 >> 1) & 7;
if (!global.pc.is_dead && !(global.pc.ocs & 4) && state == state_NORMAL && GO_can_collide_this_frame(update_idx))
{
    if (ds_grid_get(dg_barrier, 0, 0) < BARRIER_COUNT)
    {
        for (var _i = 0; _i < BARRIER_COUNT; _i++)
        {
            if (ds_grid_get(dg_barrier, _i + 1, 0))
            {
                continue;
            }
            BodyHB_w = BARRIER_W;
            BodyHB_h = BARRIER_H;
            BodyHB_xl = spawn_xl + ((BARRIER_W + BARRIER_PAD) * _i);
            BodyHB_xr = BodyHB_xl + BodyHB_w;
            BodyHB_yt = spawn_yt;
            BodyHB_yb = BodyHB_yt + BodyHB_h;
            if (collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
            {
                cs |= 16;
            }
            else
            {
                cs &= -17;
            }
            BodyHB_can_draw = 1;
            if (cs & 16)
            {
                global.pc.iframes_timer = 0;
                enemy_collide_pc_body();
                global.pc.hspd = (abs8b(global.pc.hspd) * facing_dir) & 255;
                break;
            }
        }
        if (cs & 16)
        {
            if (pc_is_cucco() || pc_is_fairy())
            {
                global.pc.is_dead = 1;
                exit;
            }
        }
    }
}
if (sub_state == SUB_STATE_IDLE || (sub_state == SUB_STATE_RAISING && !(counter & 3)))
{
    for (var _i = 1; _i < dg_barrier_W; _i++)
    {
        ds_grid_set(dg_barrier, _i, 3, 1);
    }
}
switch (sub_state)
{
    case SUB_STATE_IDLE:
        if (timer)
        {
            break;
        }
        if (!rectInViewAll(spawn_xl, spawn_yt, BARRIER_AREA_W, BARRIER_H))
        {
            break;
        }
        var _DIST = abs((xl + (BARRIER_AREA_W >> 1)) - global.pc.x);
        _DIST -= (BARRIER_AREA_W >> 1);
        if (_DIST >= 48 || global.pc.y < yt || global.pc.y >= (yt + BARRIER_H))
        {
            break;
        }
        ds_grid_set(dg_barrier, 0, 0, 0);
        for (var _i = 1; _i < dg_barrier_W; _i++)
        {
            ds_grid_set(dg_barrier, 0, 0, ds_grid_get(dg_barrier, 0, 0) + (ds_grid_get(dg_barrier, _i, 0) == 3));
        }
        if (ds_grid_get(dg_barrier, 0, 0) >= bitCount(f.crystals) && val(ds_map_find_value(global.dm_save_file_settings, "_Crystal_Required_Count"), global.RandoDungeonRequirement_MAX))
        {
            break;
        }
        ds_grid_set(dg_barrier, 0, 1, 0);
        counter = 0;
        g.pc_lock = 16777215;
        timer = 12;
        sub_state = SUB_STATE_RAISING;
        break;
    case SUB_STATE_RAISING:
        var _num = ds_grid_get(dg_barrier, 0, 1);
        if (_num)
        {
            var _STATE = ds_grid_get(dg_barrier, _num, 0);
            switch (_STATE)
            {
                case 1:
                    if (timer && audio_is_playing(SND_CRYSTAL))
                    {
                        break;
                    }
                    if (!Anim_VER || !Anim_yoff)
                    {
                        aud_play_sound(get_audio_theme_track("_RaiseBarrier"));
                        ds_grid_set(dg_barrier, _num, 0, barrier_state_RAISING);
                    }
                    break;
                case 2:
                    if (!ds_grid_get(dg_barrier, _num, 2))
                    {
                        counter = 0;
                        ds_grid_set(dg_barrier, 0, 1, 0);
                        ds_grid_set(dg_barrier, _num, 0, barrier_state_COMPLETE);
                        break;
                    }
                    ds_grid_set(dg_barrier, _num, 3, 0);
                    counter++;
                    if (!(counter & 3))
                    {
                        ds_grid_set(dg_barrier, _num, 3, 1);
                        ds_grid_set_post(dg_barrier, _num, 2, ds_grid_get(dg_barrier, _num, 2) - 1);
                    }
                    break;
            }
        }
        _num = ds_grid_get(dg_barrier, 0, 1);
        if (!_num)
        {
            Barrier_update_2a();
            _num = ds_grid_get(dg_barrier, 0, 1);
            if (_num)
            {
                ds_grid_set(dg_barrier, _num, 0, barrier_state_GREETING);
                aud_play_sound(59, 255, 0, 0.8);
                timer = 36;
            }
            else
            {
                g.pc_lock = 0;
            }
        }
        break;
    case SUB_STATE_COMPLETE:
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        break;
}
can_draw_self = 1;
if (sub_state == SUB_STATE_RAISING)
{
    ds_grid_set(dg_barrier, 0, 0, 0);
    for (var _i = 1; _i < dg_barrier_W; _i++)
    {
        ds_grid_set(dg_barrier, 0, 0, ds_grid_get(dg_barrier, 0, 0) + sign(ds_grid_get(dg_barrier, _i, 0)));
        if (ds_grid_get(dg_barrier, _i, 0) == barrier_state_COMPLETE)
        {
            if (!global.RandoDungeonRequirement_ADJUST_IN_GAME || f.crystals & (1 << (_i - 1)))
            {
                ds_map_set(f.dm_quests, g.rm_name + "_Barrier" + hex_str(_i) + "_State", ds_grid_get(dg_barrier, _i, 0));
            }
        }
    }
}
