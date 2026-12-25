if (g.ChangeRoom_timer > 0 || g.EnterRoom_SpawnGO_timer)
{
    exit;
}
if (!ARENA_X)
{
    with (BOSS_OBJ)
    {
        other.ARENA_X = arena_x;
    }
}
if (f.quest_num >= 2)
{
    Boss_can_draw = 0;
    Bottle_can_draw = 0;
    Blood_can_draw = 0;
}
triforce_pal_update();
switch (sub_state)
{
    case sub_state_BATTLE1:
        if (!Cutscene_ShadowBoss_update_1a())
        {
            break;
        }
        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
        audio_stop_sound(Audio.mus_rm_inst);
        Audio.can_play_boss_music = 0;
        var _DURATION = 47;
        p.Flash_Pal_timer = _DURATION;
        p.Flash_Bgr_timer = _DURATION;
        p.SpellFlash_PC_timer = _DURATION;
        g.cutscene_timer = 63;
        g.cutscene_part = 1;
        g.cutscene = 1;
        sub_state = sub_state_POST_BATTLE1;
        break;
    case sub_state_POST_BATTLE1:
        if (p.Flash_Bgr_timer == 1)
        {
            change_pal(p.pal_rm_def);
            var _PAL = build_pal(p.C_GRY1, p.C_GRY4, p.C_BLK1, p.C_BLK1, -2, -2, -2, -2);
            change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(Boss_PI), string_length(_PAL), _PAL));
            global.BackgroundColor_scene = p.C_BLK1;
        }
        if (g.cutscene_timer)
        {
            break;
        }
        if (!global.pc.ogr)
        {
            with (global.pc)
            {
                solid_clip_correction(0);
                hspd = 0;
                g.pc_lock = 16777215;
            }
            global.QuestTimer_state = 2;
            g.cutscene_timer = 128;
            g.cutscene_part++;
            sub_state = sub_state_WALK_PC;
        }
        break;
    case sub_state_WALK_PC:
        if (g.cutscene_timer)
        {
            if (global.pc.behavior != global.pc.behavior_CROUCH)
            {
                PC_set_behavior(global.pc.behavior_IDLE);
            }
            break;
        }
        var _TARGET_X;
        if (f.quest_num >= 2)
        {
            _TARGET_X = ARENA_X - 16;
        }
        else
        {
            _TARGET_X = ARENA_X;
        }
        g.pc_lock = 16777215;
        global.pc.WalkTo_active = 1;
        global.pc.WalkTo_x = _TARGET_X;
        global.pc.WalkTo_hspd_max = 16;
        if (global.pc.x == _TARGET_X)
        {
            global.pc.WalkTo_active = 0;
            set_xy(global.pc, _TARGET_X, global.pc.y);
            global.pc.hspd = 0;
            PC_set_behavior(global.pc.behavior_IDLE);
            global.pc.xScale = 1;
            var _X;
            if (f.quest_num >= 2)
            {
                _X = ARENA_X + (ARENA_X - global.pc.x);
            }
            else
            {
                _X = global.pc.x + 24;
            }
            with (TK_OBJ)
            {
                set_xy(id, _X, GROUND_Y - hh_);
                update_draw_xy();
            }
            g.cutscene_timer = 212 + g.timer_b;
            g.cutscene_part++;
            sub_state = sub_state_REVEAL_TK;
        }
        break;
    case sub_state_REVEAL_TK:
        var _CUE1 = 3;
        with (TK_OBJ)
        {
            tri_can_draw = 0;
            sub_state = 0;
            if (inRange(g.cutscene_timer, _CUE1, 129))
            {
                var _CUE2 = 67;
                if (g.cutscene_timer < _CUE2 || g.counter1 & 1)
                {
                    if (f.quest_num == 1 && g.cutscene_timer < _CUE2)
                    {
                        tri_can_draw = 2;
                        tri_xOff = 2 * xScale;
                        tri_yOff = -hh;
                    }
                    GO_set_sprite(id, SPR_IDLE);
                    sub_state = 1;
                }
            }
        }
        if (g.cutscene_timer >= _CUE1)
        {
            break;
        }
        var _DURATION = 64;
        p.Flash_Pal_timer = _DURATION;
        p.Flash_Bgr_timer = _DURATION;
        p.SpellFlash_PC_timer = _DURATION;
        g.timer_b1 = 21;
        audio_stop_sound(Audio.mus_rm_inst);
        if (f.quest_num == 1)
        {
            aud_play_sound(get_audio_theme_track("_GameClear"), -1, 0, -1, "_GameClear");
        }
        with (TK_OBJ)
        {
            tri_can_draw = 0;
            sub_state = 0;
        }
        g.cutscene_part++;
        if (f.quest_num == 1)
        {
            sub_state = sub_state_HOLD_TRIFORCE;
        }
        else
        {
            Boss_x = ARENA_X;
            Boss_y = global.pc.y - 16 - 8;
            Boss_Target_y = Boss_y - Boss_Raise_DIST;
            Bottle_x = Boss_x;
            Bottle_y = global.pc.y - 22;
            p.Flash_Pal_timer = 0;
            p.Flash_Bgr_timer = 0;
            p.SpellFlash_PC_timer = 0;
            p.SpellFlash_GOB_timer = 0;
            p.SpellReady_flash_timer = 0;
            aud_play_sound(get_audio_theme_track("_Cast_Spell"));
            g.cutscene_timer = 64;
            sub_state = sub_state_FILL_BOTTLE1;
        }
        break;
    case sub_state_HOLD_TRIFORCE:
        global.pc.xScale = 1;
        with (TK_OBJ)
        {
            tri_can_draw = 0;
            counter = (counter + 1) & 255;
            sub_state = 1;
        }
        g.pc_lock = 16777215;
        triforce_can_draw = 1;
        PC_set_behavior(global.pc.behavior_HOLD_ITEM4);
        if (pc_is_cucco())
        {
            global.pc.HoldItem_timer = 255;
        }
        var _HP_MAX = get_stat_max("_Heart");
        var _MP_MAX = get_stat_max("_Magic");
        if (_HP_MAX != f.hp)
        {
            g.StatRestore_timer_hp = max(255, _HP_MAX);
        }
        if (_MP_MAX != f.mp)
        {
            g.StatRestore_timer_mp = max(255, _MP_MAX);
        }
        if (g.timer_b1)
        {
            break;
        }
        with (Exit)
        {
            if ((exitNum & 240) == g.EXIT_DIR_MID)
            {
                g.exit_leave = id;
                show_debug_message("exit door");
                g.cutscene_part = 0;
                g.game_end_state = 1;
                global.QuestTimer_state = 0;
                other.sub_state = other.sub_state_DONE;
                break;
            }
        }
        break;
    case sub_state_DONE:
        if (f.quest_num == 1)
        {
            if (g.exit_leave == -4)
            {
                sub_state = sub_state_WALK_PC;
            }
        }
        else
        {
            with (TK_OBJ)
            {
                var _X = other.ARENA_X + 16;
                if (x != _X)
                {
                    var _Y = get_ground_y(_X, viewYC(), 1) - 8;
                    set_xy(id, _X, _Y);
                }
            }
        }
        break;
    case sub_state_FILL_BOTTLE1:
        g.pc_lock = 16777215;
        if (Boss_y <= (Boss_Target_y + (Boss_Raise_DIST - (Boss_Raise_DIST >> 2))))
        {
            Boss_can_draw = 1;
        }
        else
        {
            Boss_can_draw = g.counter1 & 1;
        }
        if (g.cutscene_timer)
        {
            var _IDX = (g.cutscene_timer >> 1) & 3;
            if (!_IDX)
            {
                Boss_pi = Boss_PI;
            }
            else
            {
                Boss_pi = ds_grid_get(p.dg_PI_SEQ, 4, _IDX);
            }
        }
        else
        {
            var _TIMING = 8;
            if (Boss_y < (Boss_Target_y + (Boss_Raise_DIST >> 2)))
            {
                _TIMING = _TIMING >> 1;
            }
            if (g.counter1 & _TIMING && g.counter1 & (_TIMING >> 1))
            {
                Boss_pi = global.PI_MOB_PUR;
            }
            else
            {
                Boss_pi = Boss_PI;
            }
        }
        if (!(g.counter1 & 15))
        {
            Boss_y--;
        }
        if (Boss_y <= Boss_Target_y)
        {
            Boss_y = Boss_Target_y;
            g.cutscene_timer = 32;
            sub_state = sub_state_FILL_BOTTLE2;
        }
        break;
    case sub_state_FILL_BOTTLE2:
        g.pc_lock = 16777215;
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        var _TIMING = 4;
        if (g.counter1 & _TIMING && g.counter1 & (_TIMING >> 1))
        {
            Boss_pi = global.PI_MOB_PUR;
        }
        else
        {
            Boss_pi = Boss_PI;
        }
        if (g.cutscene_timer)
        {
            break;
        }
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        g.cutscene_timer = 48;
        sub_state = sub_state_FILL_BOTTLE3;
        break;
    case sub_state_FILL_BOTTLE3:
        g.pc_lock = 16777215;
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        if (g.cutscene_timer)
        {
            switch ((g.cutscene_timer >> 1) & 3)
            {
                case 0:
                    Boss_pi = Boss_PI;
                    break;
                case 1:
                    Boss_pi = global.PI_MOB_ORG;
                    break;
                case 2:
                    Boss_pi = global.PI_MOB_RED;
                    break;
                case 3:
                    Boss_pi = global.PI_MOB_BLU;
                    break;
            }
        }
        if (g.cutscene_timer)
        {
            break;
        }
        Boss_pi = Boss_PI;
        Blood_x = Boss_x;
        Blood_yt = Boss_y;
        Blood_h = 2;
        Blood_yb = Blood_yt + Blood_h;
        Blood_yb_MAX = Bottle_y + 7;
        sub_state = sub_state_FILL_BOTTLE4;
        break;
    case sub_state_FILL_BOTTLE4:
        g.pc_lock = 16777215;
        Blood_can_draw = 1;
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        var _TIMING = 2;
        if (g.counter1 & _TIMING && g.counter1 & (_TIMING >> 1))
        {
            Boss_pi = global.PI_MOB_PUR;
        }
        else
        {
            Boss_pi = Boss_PI;
        }
        if (g.cutscene_timer)
        {
            break;
        }
        if (!(g.counter1 & 7))
        {
            Blood_yb = min(Blood_yb + 2, Blood_yb_MAX);
        }
        if (Blood_yb >= Blood_yb_MAX)
        {
            Blood_yb = Blood_yb_MAX;
            BottleLiquid_level++;
            ds_map_set(f.dm_quests, "_Bottle01_State", 1);
            sub_state = sub_state_FILL_BOTTLE5;
        }
        Blood_h = Blood_yb - Blood_yt;
        break;
    case sub_state_FILL_BOTTLE5:
        g.pc_lock = 16777215;
        Blood_can_draw = 1;
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        if (!(g.counter1 & 15))
        {
            BottleLiquid_level++;
        }
        if (BottleLiquid_level >= 6)
        {
            g.cutscene_timer = 32;
            sub_state = sub_state_FILL_BOTTLE6;
        }
        break;
    case sub_state_FILL_BOTTLE6:
        g.pc_lock = 16777215;
        Blood_can_draw = !(g.counter1 & 1);
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        Blood_can_draw = 0;
        BottleLiquid_level = 0;
        Bottle_spr = Bottle_SPR2;
        sub_state = sub_state_FILL_BOTTLE7;
        break;
    case sub_state_FILL_BOTTLE7:
        g.pc_lock = 16777215;
        Boss_can_draw = 1;
        Bottle_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        if (!(g.counter1 & 7))
        {
            Boss_vspd = min(Boss_vspd + 1, 7);
        }
        Boss_y += Boss_vspd;
        if (Boss_y >= (viewYB() + 48))
        {
            if (pc_is_cucco())
            {
                global.pc.HoldItem_timer = 255;
            }
            Bottle_spr = Bottle_SPR2;
            Bottle_x = global.pc.x;
            Bottle_y = global.pc.y - 23;
            PC_set_behavior(global.pc.behavior_HOLD_ITEM2);
            audio_stop_sound(Audio.mus_rm_inst);
            aud_play_sound(get_audio_theme_track("_GetItem01"), -1, 0, -1, "_GetItem01");
            g.cutscene_timer = 192;
            sub_state = sub_state_HOLD_BOTTLE;
        }
        break;
    case sub_state_HOLD_BOTTLE:
        Bottle_can_draw = 1;
        if (g.cutscene_timer)
        {
            break;
        }
        var _HP_MAX = get_stat_max("_Heart");
        var _MP_MAX = get_stat_max("_Magic");
        if (_HP_MAX != f.hp)
        {
            g.StatRestore_timer_hp = max(255, _HP_MAX);
        }
        if (_MP_MAX != f.mp)
        {
            g.StatRestore_timer_mp = max(255, _MP_MAX);
        }
        PC_set_behavior(global.pc.behavior_IDLE);
        g.pc_lock = 0;
        global.pc.hspd = 0;
        g.cutscene = 0;
        g.cutscene_ctr = 0;
        g.view_lock &= ~g.view_lock_boss;
        g.view_lock_boss = 0;
        sub_state = sub_state_DONE;
        break;
}
if (f.quest_num >= 2 && sub_state > sub_state_REVEAL_TK)
{
    with (TK_OBJ)
    {
        if (other.sub_state < other.sub_state_HOLD_BOTTLE)
        {
            counter = (counter + 1) & 255;
        }
        else
        {
            counter = 24;
        }
        if (other.sub_state == other.sub_state_DONE)
        {
            sub_state = 2;
        }
        else
        {
            sub_state = 1;
        }
    }
}
