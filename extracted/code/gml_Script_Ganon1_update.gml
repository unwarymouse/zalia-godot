x_prev = x;
y_prev = y;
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
    case sub_state_SUMMON1:
        if (timer)
        {
            break;
        }
        if (f.items & 2097152 && val(ds_map_find_value(f.dm_quests, "_Bottle01_State")) && ds_list_find_value(g.dl_spell_history, ds_list_size(g.dl_spell_history) - 1) == 256)
        {
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            Audio.can_play_boss_music = 0;
            g.pc_lock = 16777211;
            global.pc.xScale = sign_(x > global.pc.x);
            if (global.pc.xl < arena_xl)
            {
                timer = 0;
                sub_state = sub_state_PC_WALK1;
            }
            else
            {
                timer = 0;
                sub_state = sub_state_SUMMON2;
            }
        }
        break;
    case sub_state_PC_WALK1:
        if (timer)
        {
            break;
        }
        if (!global.pc.ogr)
        {
            var _X = arena_xl + 56;
            g.pc_lock = 16777215;
            global.pc.WalkTo_active = 1;
            global.pc.WalkTo_x = _X;
            global.pc.WalkTo_hspd_max = 16;
            if (global.pc.x == _X)
            {
                global.pc.WalkTo_active = 0;
                global.pc.hspd = 0;
                timer = 0;
                sub_state = sub_state_SUMMON2;
            }
        }
        break;
    case sub_state_PC_POSITION2:
        Crystal_sprite_state = 2;
        if (timer)
        {
            break;
        }
        if (global.pc.x >= (arena_xl + 56))
        {
            g.pc_lock = 16777211;
            timer = 0;
            sub_state = sub_state_PC_POSITION3;
        }
        break;
    case sub_state_PC_POSITION3:
        Crystal_sprite_state = 2;
        if (timer)
        {
            break;
        }
        if (!global.pc.ogr)
        {
            g.pc_lock = 16777215;
            timer = 0;
            sub_state = sub_state_SUMMON5;
        }
        break;
    case sub_state_SUMMON2:
        if (timer)
        {
            break;
        }
        if (!global.pc.ogr && !p.Flash_Pal_timer)
        {
            if (global.pc.cs_btm_inst == id && global.pc.y < yt)
            {
                walking_pc_to_target = 1;
            }
            PC_set_behavior(global.pc.behavior_IDLE);
            g.pc_lock = 16777215;
            timer = 64;
            sub_state = sub_state_SUMMON3;
        }
        break;
    case sub_state_SUMMON3:
        Bottle_can_draw = !timer || timer & 1;
        if (!(g.counter1 & 7))
        {
            Bottle_x = x;
            Bottle_y = max(Bottle_y - 1, Bottle_y_MIN);
            Bottle_yt = Bottle_y - 8;
            Bottle_yb = Bottle_y + 8;
            if (Bottle_y == Bottle_y_MIN)
            {
                Blood_h = 2;
                Blood_yt = Bottle_yt + 7;
                Blood_yb = Blood_yt + Blood_h;
                Blood_yb_MAX = yt + 32;
                timer = 96;
                sub_state = sub_state_SUMMON4;
            }
        }
        break;
    case sub_state_SUMMON4:
        Bottle_can_draw = 1;
        if (timer)
        {
            break;
        }
        BottleLiquid_can_draw = 1;
        BottleLiquid_level = ds_list_size(dl_BottleLiquid_SPRITES);
        Bottle_sprite = Bottle_SPRITE1;
        Bottle_yscale = -1;
        timer = 0;
        sub_state = sub_state_POUR_BLOOD;
        break;
    case sub_state_POUR_BLOOD:
        Bottle_can_draw = 1;
        if (timer)
        {
            break;
        }
        Blood_can_draw = 1;
        var _TIMING = 8;
        if (!(g.counter1 & (_TIMING - 1)))
        {
            if (Blood_yb < Blood_yb_MAX)
            {
                Blood_yb += 2;
            }
            if (!BottleLiquid_level)
            {
                BottleLiquid_can_draw = 0;
                Blood_yt += 2;
                if (Blood_h < ((Blood_yb_MAX - Bottle_yb) >> 2))
                {
                    Crystal_sprite_state = 2;
                }
            }
            if (g.counter1 & _TIMING && BottleLiquid_level)
            {
                BottleLiquid_level--;
            }
        }
        Blood_h = Blood_yb - Blood_yt;
        if (!Blood_h)
        {
            Blood_can_draw = 0;
            timer = 64;
            sub_state = sub_state_SUMMON5;
        }
        break;
    case sub_state_SUMMON5:
        Bottle_can_draw = timer & 1 && timer > 24;
        if (timer)
        {
            break;
        }
        Bottle_can_draw = 0;
        Crystal_sprite_state = 3;
        var _DURATION = p.SpellFlash_DURATION1;
        p.Flash_Pal_timer = _DURATION;
        p.Flash_Bgr_timer = _DURATION;
        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
        timer = 128;
        sub_state = sub_state_SUMMON6;
        break;
    case sub_state_SUMMON6:
        global.BackgroundColor_scene = Background_COLOR01;
        if (p.Flash_Bgr_timer == 2)
        {
            var _PAL = build_pal(p.C_GRY4, p.C_ORG2, p.C_BLK1, p.C_BLK1, p.C_GRY4, p.C_ORG2, p.C_BLK1, -2);
            change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(global.PI_BGR4), string_length(_PAL), _PAL));
        }
        if (g.counter1 & 2)
        {
            palidx_def = PALIDX1;
        }
        else
        {
            palidx_def = PALIDX2;
        }
        if (timer)
        {
            break;
        }
        timer = 48;
        sub_state = sub_state_SUMMON7;
        break;
    case sub_state_SUMMON7:
        palidx_def = PALIDX2;
        if (timer)
        {
            break;
        }
        timer = 48;
        sub_state = sub_state_RIVIVING;
        break;
    case sub_state_RIVIVING:
        var _TIMING = 8;
        if (yb > Ground_y)
        {
            g.ScreenShake_timer = 16;
            g.ScreenShake_strength_x = 1;
            g.ScreenShake_strength_y = 1;
            if (!(g.counter1 & (_TIMING - 1)))
            {
                aud_play_sound(get_audio_theme_track("_BridgeCrumble"), 0, 0, 0.7);
            }
        }
        if (timer)
        {
            break;
        }
        if (!(g.counter1 & (_TIMING - 1)))
        {
            if (g.counter1 & _TIMING && DoorBlocks_count < DoorBlocks_COUNT)
            {
                for (var _i = 0; _i < 4; _i++)
                {
                    var _x = (Door_xl >> 3) + (_i & 1);
                    var _y = (Door_yt >> 3) + (DoorBlocks_count << 1) + (_i > 1);
                    _x = _x << 3;
                    _y = _y << 3;
                    tile_change_1a(Door_DEPTH, _x, _y, Door_TS, Door_TSRC + ((_i > 1) << 4) + (_i & 1), 1);
                }
                DoorBlocks_count++;
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
            }
            if (yb > Ground_y)
            {
                if (!(g.counter1 & _TIMING))
                {
                    aud_play_sound(get_audio_theme_track("_BlockBreak"), 0, 0, 0.2);
                }
                set_xy(id, x, y - 1);
                Crystal_x = x + Crystal_xoff;
                Crystal_y = y + Crystal_yoff;
            }
            if (yb <= Ground_y && DoorBlocks_count >= DoorBlocks_COUNT)
            {
                timer = 0;
                sub_state = sub_state_PRE_BATTLE;
            }
        }
        break;
    case sub_state_DIALOGUE1:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_PRE_BATTLE:
        g.ScreenShake_timer = 0;
        g.ScreenShake_strength_x = 0;
        g.ScreenShake_strength_y = 0;
        g.pc_lock = 0;
        var _DATAKEY = dk_spawn + "_Battle" + "_Count" + "_Quest" + hex_str(f.quest_num);
        ds_map_set(f.dm_quests, _DATAKEY, val(ds_map_find_value(f.dm_quests, _DATAKEY)) + 1);
        set_xy(id, x, Ground_y - hh_);
        Boss_play_battle_music();
        timer1 = 192;
        BattleState = BattleState_ATTACK1_INIT;
        timer = 0;
        sub_state = sub_state_BATTLE;
        break;
    case sub_state_BATTLE:
        if (timer)
        {
            break;
        }
        Ganon1_update_battle();
        break;
    case sub_state_DIALOGUE2:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_REMOVE_FLOOR1:
        if (timer)
        {
            break;
        }
        var _CLMS = arena_w >> 4;
        var _ROWS = ds_grid_width(dg_Ground);
        var _TS = 13;
        var _TSRC = "8E8F9E9F";
        for (var _i = 0; _i < _ROWS; _i++)
        {
            var _row = (GROUND_Y >> 3) + (_i << 1);
            for (var _j = 0; _j < _CLMS; _j++)
            {
                var _clm = (arena_xl >> 3) + (_j << 1);
                for (var _k = 0; _k < 4; _k++)
                {
                    var _x = (_clm + (_k & 1)) << 3;
                    var _y = (_row + (_k > 1)) << 3;
                    tile_change_1a(Ground_DEPTH, _x, _y, _TS, str_hex(_TSRC, _k), 1);
                }
            }
        }
        aud_play_sound(get_audio_theme_track("_BlockBreak"));
        timer = 8;
        sub_state = sub_state_REMOVE_FLOOR2;
        break;
    case sub_state_REMOVE_FLOOR2:
        if (timer)
        {
            break;
        }
        var _CLMS = arena_w >> 4;
        var _ROWS = ds_grid_width(dg_Ground);
        for (var _i = 0; _i < _ROWS; _i++)
        {
            var _row = (GROUND_Y >> 3) + (_i << 1);
            for (var _j = 0; _j < _CLMS; _j++)
            {
                var _clm = (arena_xl >> 3) + (_j << 1);
                for (var _k = 0; _k < 4; _k++)
                {
                    var _x = (_clm + (_k & 1)) << 3;
                    var _y = (_row + (_k > 1)) << 3;
                    tile_change_1a(Ground_DEPTH, _x, _y, 0, 0, 0);
                }
            }
        }
        timer = 0;
        sub_state = sub_state_DONE;
        break;
    case sub_state_DONE:
        if (timer)
        {
            break;
        }
        break;
}
Ganon2_update_3();
PC_HB1_xl = global.pc.xl + PC_HB1_XLOFF;
PC_HB1_yt = global.pc.yt + PC_HB1_YTOFF;
if (Collision_VER == 2 || Collision_VER == 3)
{
    var _C1 = rectInRect(xl, yt, ww, hh, PC_HB1_xl, PC_HB1_yt, PC_HB1_W, PC_HB1_H);
    if (pc_is_inside)
    {
        pc_is_inside = _C1;
    }
    else if (_C1)
    {
        var _PC_HB_XL_PREV = (global.pc.x_prev - global.pc.ww_) + PC_HB1_XLOFF;
        var _PC_HB_YT_PREV = (global.pc.y_prev - global.pc.hh_) + PC_HB1_YTOFF;
        if (!rectInRect(x_prev - ww_, y_prev - hh_, ww, hh, _PC_HB_XL_PREV, _PC_HB_YT_PREV, PC_HB1_W, PC_HB1_H))
        {
            var _x = global.pc.x;
            var _y = global.pc.y;
            if (!wINw(_PC_HB_XL_PREV, PC_HB1_W, x_prev - ww_, ww))
            {
                if (global.pc.x_prev < x_prev)
                {
                    _x = clamp(global.pc.x, pc_x_min, max(pc_x_min, xl - (PC_HB1_W >> 1)));
                }
                else
                {
                    _x = clamp(global.pc.x, min(pc_x_max, xr + (PC_HB1_W >> 1)), pc_x_max);
                }
            }
            else if (global.pc.y_prev < y_prev)
            {
                _y = yt - global.pc.hh_;
                _y += 2;
            }
            else
            {
                var _y_max = min(get_ground_y(global.pc.csBtm1X, yb, 1, global.pc.csBtm1Y, 1), get_ground_y(global.pc.csBtm2X, yb, 1, global.pc.csBtm2Y, 1));
                _y_max -= global.pc.hh_;
                _y_max += 1;
                _y = clamp(global.pc.y, (yb - 2) + global.pc.hh_, _y_max);
            }
            _x = clamp(_x, pc_x_min, pc_x_max);
            with (global.pc)
            {
                var _X_PREV = x;
                var _Y_PREV = y;
                set_xy(id, _x, _y);
                var _X_CHANGE = x - _X_PREV;
                var _Y_CHANGE = y - _Y_PREV;
                x_change += _X_CHANGE;
                y_change += _Y_CHANGE;
                if (abs(_X_CHANGE))
                {
                    hspd = min(abs(x_change), 4);
                    hspd = hspd << 4;
                    hspd *= sign(x_change);
                    hspd &= 255;
                    if (abs(x_change))
                    {
                        hspd_impel = sign_(x_change);
                    }
                    else
                    {
                        hspd_impel = sign_(_X_CHANGE);
                    }
                }
            }
        }
    }
    if (Collision_VER == 3)
    {
        Ganon1_update_battle_2a();
    }
    var _i = ds_list_size(dl_ONEWAY_RC) - 1;
    while (_i >= 0)
    {
        var _clm = (ds_list_find_value(dl_ONEWAY_RC, _i) >> 0) & 255;
        var _row = (ds_list_find_value(dl_ONEWAY_RC, _i) >> 8) & 255;
        if (point_in_rect((_clm << 3) + 4, (_row << 3) + 4, xl, yt, ww, hh))
        {
            ds_grid_set(global.dg_solid, _clm, _row, 0);
        }
        else
        {
            ds_grid_set(global.dg_solid, _clm, _row, 2);
        }
        _i--;
    }
}
if (walking_pc_to_target)
{
    var _TARGET_X = 168;
    var _HSPD_MAX = 16;
    if (global.pc.x > (_TARGET_X - (_HSPD_MAX >> 4)))
    {
        g.pc_lock = 1019;
        with (global.pc)
        {
            PC_update_vertical();
        }
        g.pc_lock = 16777215;
        if (walk_pc_to_x(_TARGET_X, _HSPD_MAX))
        {
            walking_pc_to_target = 0;
            global.pc.hspd = 0;
            global.pc.xScale = 1;
            PC_set_behavior(global.pc.behavior_IDLE);
            g.pc_lock = 16777215;
        }
    }
}
