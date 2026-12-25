hspd = 0;
if (!NPC_update_1())
{
    Merchant_update_1();
    if (sub_state == sub_state_IDLE || sub_state == sub_state_DONE)
    {
        NPC_update_2();
    }
}
if (ver == 3)
{
    if (Minigame_timer)
    {
        Minigame_timer--;
        if (!Minigame_timer)
        {
            with (Blooby)
            {
                damage_gob(id, max(hp, 0), 0);
            }
        }
    }
}
switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        prize_num = 0;
        dialogue_ver = "A";
        Minigame_timer = 0;
        Minigame_display_timer_can_draw = 0;
        if (is_talking && g.dialogue_source == id)
        {
            g.gui_state = g.gui_state_DIALOGUE3;
            sub_state = sub_state_OFFER;
        }
        break;
    case sub_state_OFFER:
        if (timer)
        {
            break;
        }
        if (g.gui_state != g.gui_state_NONE)
        {
            break;
        }
        Minigame_display_timer_can_draw = 0;
        if (g.DIALOGUE_WINDOW.cursor_option == Input.L)
        {
            if (f.xp >= COST)
            {
                f.xpDrain += COST;
                if (ver == 3)
                {
                    if (pc_is_fairy() || (pc_is_cucco() && !(f.Cucco_skills & f.CuccoSkill_THRUST_D)))
                    {
                        g.spells_active &= -9;
                        var _DURATION = p.SpellFlash_DURATION1;
                        p.Flash_Pal_timer = _DURATION;
                        p.SpellFlash_PC_timer = _DURATION;
                        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
                        with (global.pc)
                        {
                            PC_update_1a();
                            set_xy(id, x, other.yb - hh_);
                        }
                    }
                    with (LoDoA)
                    {
                        counter = -1;
                    }
                    timer = 0;
                    sub_state = sub_state_UNLOCK;
                    break;
                }
                else
                {
                    if (ver == 2)
                    {
                        g.StatRestore_timer_hp = max(255, get_stat_max("_Heart"));
                    }
                    minigame_inst = GameObject_create(MINIGAME_X - 8, yt, MINIGAME_OBJ, MINIGAME_VER);
                }
                sub_state = sub_state_GAME;
            }
            else
            {
                NPC_activate_dialogue();
                sub_state = sub_state_LOWP;
            }
        }
        else
        {
            sub_state = sub_state_IDLE;
        }
        break;
    case sub_state_LOWP:
        Minigame_display_timer_can_draw = 0;
        dialogue_ver = "B";
        if (timer)
        {
            break;
        }
        if (g.gui_state != g.gui_state_NONE)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_IDLE;
        break;
    case sub_state_UNLOCK:
        Minigame_display_timer_can_draw = 0;
        if (timer)
        {
            break;
        }
        if (instance_exists(LoDoA))
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_WALK_PC;
        break;
    case sub_state_WALK_PC:
        Minigame_display_timer_can_draw = 0;
        if (timer)
        {
            break;
        }
        if (global.pc.ogr)
        {
            break;
        }
        timer = 1;
        sub_state = sub_state_PRE_GAME1;
        break;
    case sub_state_PRE_GAME1:
        Minigame_display_timer_can_draw = 0;
        if (timer)
        {
            break;
        }
        Minigame_timer = max(0, Minigame_DUR1 - 1);
        Minigame_display_timer_can_draw = 1;
        aud_play_sound(SND_GAME_START);
        audio_group_stop_all(1);
        Audio.can_play_mus_rm_body = 0;
        Audio.can_play_boss_music = 0;
        timer = round(audio_sound_length(SND_GAME_START) * room_speed);
        timer += 2;
        sub_state = sub_state_PRE_GAME2;
        break;
    case sub_state_PRE_GAME2:
        Minigame_display_timer_can_draw = 1;
        if (timer && audio_is_playing(SND_GAME_START))
        {
            break;
        }
        timer = 0;
        var _POSITIONS = "6F2C5E2C4D253C282C24232C1527";
        var _i = (string_length(_POSITIONS) >> 2) - 1;
        while (_i >= 0)
        {
            var _x = str_hex(string_copy(_POSITIONS, (_i << 2) + 3, 2)) << 3;
            var _y = str_hex(string_copy(_POSITIONS, (_i << 2) + 1, 2)) << 3;
            with (GameObject_create(_x, _y, 223, 1))
            {
                hspd = 0;
                with (GOC1_create(xl + 4, yt, 1, 249, 1, id))
                {
                    GO_depth_init(other.depth - 1);
                }
            }
            _i--;
        }
        aud_play_sound(Audio.SND_STEP_1A);
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        aud_play_sound(MUS_GAME_ACTIVE, Audio.PRIORITY_TOP, 1, -1, MUS_GAME_THEME);
        timer = 0;
        sub_state = sub_state_GAME;
        break;
    case sub_state_GAME:
        Minigame_display_timer_can_draw = 1;
        if (ver == 3)
        {
            g.pc_lock = 0;
            NPC_B_update_1();
            break;
        }
        if (minigame_inst.sub_state == minigame_inst.ST_SUB1_NPC1)
        {
            var _POINTS = minigame_inst.points;
            var _MAX = minigame_inst.POINTS_MAX;
            if (_POINTS >= (_MAX - POINTS_PRIZE_1))
            {
                prize_num = 1;
            }
            else if (_POINTS >= (_MAX - POINTS_PRIZE_2))
            {
                prize_num = 2;
            }
            else if (_POINTS >= (_MAX - POINTS_PRIZE_3))
            {
                prize_num = 3;
            }
            else
            {
                prize_num = 0;
            }
            if (prize_num)
            {
                dialogue_ver = "C";
            }
            else
            {
                dialogue_ver = "D";
            }
            NPC_activate_dialogue();
            timer = 0;
            sub_state = sub_state_RESULT;
        }
        break;
    case sub_state_POST_GAME1:
        Minigame_display_timer_can_draw = 1;
        if (timer)
        {
            break;
        }
        aud_play_sound(SND_GAME_DONE);
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        audio_group_stop_all(1);
        timer = round(audio_sound_length(SND_GAME_START) * room_speed);
        timer += 2;
        sub_state = sub_state_POST_GAME2;
        break;
    case sub_state_POST_GAME2:
        Minigame_display_timer_can_draw = 1;
        if (timer && audio_is_playing(SND_GAME_DONE))
        {
            break;
        }
        timer = 0;
        if (Minigame_timer)
        {
            Minigame_timer = 1;
        }
        timer = 16;
        sub_state = sub_state_POST_GAME3;
        break;
    case sub_state_POST_GAME3:
        Minigame_display_timer_can_draw = !!Minigame_timer;
        if (timer)
        {
            break;
        }
        Audio.can_play_mus_rm_body = 1;
        timer = 0;
        sub_state = sub_state_POST_GAME4;
        break;
    case sub_state_POST_GAME4:
        Minigame_display_timer_can_draw = sign(Minigame_timer);
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_DONE;
        break;
    case sub_state_RESULT:
        if (timer)
        {
            break;
        }
        if (g.gui_state != g.gui_state_NONE)
        {
            break;
        }
        if (prize_num)
        {
            if (ver == 1 || ver == 2)
            {
                var _X = PRIZE_1_CLM + ((PRIZE_AREA_CLMS + PRIZE_AREAS_PAD) * (prize_num - 1));
                _X = _X << 3;
                var _Y = (g.rm_rows - 32) + 10;
                _Y = _Y << 3;
                for (var _i = 0; _i < PRIZE_AREA_CLMS; _i++)
                {
                    tile_change_1a(176, _X + (_i << 3), _Y, 0, 0, 0);
                }
                aud_play_sound(get_audio_theme_track("_BlockBreak"));
                aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            }
            timer = 0;
            sub_state = sub_state_DONE;
        }
        else
        {
            timer = 0;
            sub_state = sub_state_IDLE;
        }
        break;
    case sub_state_DONE:
        Minigame_display_timer_can_draw = sign(Minigame_timer);
        if (timer)
        {
            break;
        }
        dialogue_ver = "E";
        break;
}
