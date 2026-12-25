if (timer1)
{
    timer1--;
}
if (timer2)
{
    timer2--;
}
if (timerA)
{
    timerA--;
}
if (RoarCooldown_timer)
{
    RoarCooldown_timer--;
}
if (RoarDelay_timer)
{
    RoarDelay_timer--;
    if (!RoarDelay_timer)
    {
        aud_play_sound(Audio.SND_BOSS_ROAR);
    }
}
if (Explosion_timer)
{
    Explosion_timer--;
}
SkullClingState = SkullClingState_CLING;
switch (sub_state)
{
    case sub_state_PHASE1:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_PHASE2:
        if (g.EnterRoom_control_timer)
        {
            break;
        }
        Crystal_x = x;
        Crystal_y = y;
        Ganon2_update_6(32, 1);
        if (Ganon2_update_4() && xl > g.rm_w)
        {
            ds_map_set(f.dm_quests, object_get_name(Ganon3) + "_Phase" + "02", 1);
            timer = 0;
            sub_state = sub_state_DONE;
        }
        break;
    case sub_state_PHASE3:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_PHASE4:
        if (timer)
        {
            break;
        }
        break;
    case sub_state_RM_ENTER:
        if (timer)
        {
            break;
        }
        if (g.EnterRoom_control_timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_INTRO1;
        break;
    case sub_state_DIALOGUE1:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_INTRO1;
        break;
    case sub_state_INTRO1:
        if (timer)
        {
            break;
        }
        if (abs(global.pc.x - x) < 152)
        {
            g.pc_lock = 16777215;
            timer = 0;
            sub_state = sub_state_INTRO2;
        }
        break;
    case sub_state_INTRO2:
        if (timer)
        {
            break;
        }
        if (DoorBlocks_count < DoorBlocks_COUNT)
        {
            if (!(g.counter1 & 15))
            {
                for (var _i = 0; _i < 4; _i++)
                {
                    var _x = (Door_xl >> 3) + (_i & 1);
                    var _y = (Door_yt >> 3) + (DoorBlocks_count << 1) + (_i > 1);
                    _x = _x << 3;
                    _y = _y << 3;
                    tile_change_1a(160, _x, _y, 22, 238 + ((_i > 1) << 4) + (_i & 1), 1);
                }
                DoorBlocks_count++;
                aud_play_combo1(13);
            }
        }
        else
        {
            timer = 16;
            sub_state = sub_state_INTRO3;
        }
        break;
    case sub_state_INTRO3:
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        Boss_play_battle_music();
        BattleState = BattleState_DECIDE_ATTACK;
        timer = 0;
        sub_state = sub_state_BATTLE;
        break;
    case sub_state_BATTLE:
        if (Ganon3_update_battle())
        {
            aud_play_sound(get_audio_theme_track("_EnemyDeath"), 0, 0, 0.7);
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            Audio.can_play_boss_music = 0;
            stun_timer = timer2 - (EXPLOSION_DUR3 - 16);
            timer = 0;
            sub_state = sub_state_POST_BATTLE1;
        }
        else if (Audio.can_play_boss_music && !audio_is_playing(MusicBattle_BODY))
        {
            if (!MusicBattle_INTRO || !audio_is_playing(MusicBattle_INTRO))
            {
                aud_play_sound(MusicBattle_BODY, Audio.PRIORITY_TOP, 1, -1, MusicBattle_THEME);
            }
        }
        break;
    case sub_state_POST_BATTLE1:
        if (timer)
        {
            break;
        }
        switch (DEV_BattleEnding_current)
        {
            case 1:
                updateY();
                vspd = clamp(vspd, vspd_grav, 127 - vspd_grav);
                var _Y = g.rm_h + 64;
                if (_Y < yt && _Y < global.pc.yt)
                {
                    with (Exit)
                    {
                        if (side & 4)
                        {
                            g.exit_leave = id;
                            break;
                        }
                    }
                    if (g.exit_leave != -4)
                    {
                        state = 0;
                        timer = 0;
                        sub_state = sub_state_DONE;
                        exit;
                    }
                }
                break;
            case 2:
                despawn_all_goc();
                aud_play_combo1(12);
                stun_timer = 40;
                stun_timer += 16;
                timer = stun_timer >> 1;
                sub_state = sub_state_POST_BATTLE2;
                break;
        }
        break;
    case sub_state_POST_BATTLE2:
        if (timer)
        {
            break;
        }
        Explosion_timer = EXPLOSION_DUR2;
        timer1 = (Explosion_timer - EXPLOSION_CUE2) + 1;
        timer = 0;
        sub_state = sub_state_EXPLODE_BODY;
        break;
    case sub_state_POST_BATTLE3:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_EXPLODE_BODY;
        break;
    case sub_state_EXPLODE_BODY:
        if (timer)
        {
            break;
        }
        if (Explosion_timer & 1 && Explosion_timer < EXPLOSION_DUR1)
        {
            var _COUNT = 1 + inRange(Explosion_timer, 12, 64);
            var _i = _COUNT - 1;
            while (_i >= 0)
            {
                if (avail_uidx_goc(32) == -1)
                {
                    break;
                }
                var _x = Skull_x + (irandom(11) * sign_(irandom(1)));
                var _y = Skull_y + (irandom(11) * sign_(irandom(1)));
                _x -= 8;
                _y -= 7;
                GOC1_create(_x, _y, facing_dir, 249, 1, id);
                _i--;
            }
            if (Explosion_timer > (EXPLOSION_DUR1 - 40))
            {
                if (avail_uidx_goc(32) == -1)
                {
                    break;
                }
                var _x = x + (irandom(ww_ - 1) * sign_(irandom(1)));
                var _y = y + (irandom(hh_ - 1) * sign_(irandom(1)));
                _x -= 8;
                _y -= 7;
                GOC1_create(_x, _y, facing_dir, 249, 1, id);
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
        if (!Explosion_timer)
        {
            can_draw_self = 0;
            audio_stop_sound(Audio.mus_rm_inst);
            timer = 96;
            sub_state = sub_state_FANFARE_PRE1;
        }
        break;
    case sub_state_DIALOGUE2:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_DONE;
        break;
    case sub_state_FANFARE_PRE1:
        if (timer)
        {
            break;
        }
        if (global.pc.ogr)
        {
            break;
        }
        with (global.pc)
        {
            set_xy(id, x, other.GROUND_Y - hh_);
            hspd = 0;
            vspd = 0;
            PC_set_behavior(behavior_IDLE);
        }
        g.pc_lock = 16777215;
        global.QuestTimer_state = 2;
        aud_play_sound(Fanfare_MUSIC, -1, 0, -1, Fanfare_THEME);
        timer = 0;
        sub_state = sub_state_FANFARE;
        break;
    case sub_state_FANFARE:
        if (fanfare_failsafe_timer)
        {
            fanfare_failsafe_timer--;
        }
        if (timer)
        {
            break;
        }
        if (!fanfare_failsafe_timer || !audio_is_playing(Fanfare_MUSIC))
        {
            timer = 96;
            sub_state = sub_state_FANFARE_DONE;
        }
        break;
    case sub_state_FANFARE_DONE:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_EXIT_RM;
        break;
    case sub_state_EXIT_RM:
        if (timer)
        {
            break;
        }
        g.game_end_state = 0;
        with (Exit)
        {
            if ((exitNum & 240) == g.EXIT_DIR_MID)
            {
                g.exit_leave = id;
                show_debug_message("exit door");
                g.cutscene_part = 0;
                g.game_end_state = 1;
                global.QuestTimer_state = 0;
                break;
            }
        }
        if (g.game_end_state)
        {
            timer = 0;
            sub_state = sub_state_DONE;
        }
        break;
    case sub_state_DONE:
        if (timer)
        {
            break;
        }
        exit;
        break;
}
if (SkullClingState == SkullClingState_CLING && sub_state <= sub_state_BATTLE)
{
    Skull_x = x;
    Skull_y = y;
}
update_EF11();
GO_update_cs();
Ganon3_Fire_update();
Ganon3_ProjRain_update();
