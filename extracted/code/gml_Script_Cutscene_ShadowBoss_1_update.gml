if (g.ChangeRoom_timer > 0 || g.EnterRoom_SpawnGO_timer)
{
    exit;
}
if (!g.cutscene && !Cutscene_ShadowBoss_update_1a())
{
    with (TK_OBJ)
    {
        if (f.quest_num >= 2)
        {
            set_xlyt(id, spawn_xl - 16, spawn_yt);
        }
        counter = (counter + 1) & 255;
        if (f.quest_num == 1)
        {
            tri_can_draw = 1;
        }
        sub_state = 1;
    }
    var _ARENA_X = g.rm_w_;
    with (BOSS_OBJ)
    {
        _ARENA_X = arena_x;
    }
    if (viewXC() >= _ARENA_X)
    {
        set_camera_xy(_ARENA_X - viewW_(), viewYT());
        g.view_lock_boss = 3;
        g.view_lock |= (g.view_lock_boss | g.view_lock_rm);
        global.pc.hspd = 0;
        if (!global.pc.ogr)
        {
            with (global.pc)
            {
                solid_clip_correction(0);
                PC_set_behavior(behavior_IDLE);
                xScale = 1;
            }
            g.pc_lock = 16777215;
            g.cutscene = 1;
            g.cutscene_part = 1;
            g.cutscene_timer = 255;
            with (TK_OBJ)
            {
                sub_state++;
            }
        }
    }
}
triforce_pal_update();
if (!g.cutscene)
{
    exit;
}
switch (g.cutscene_part)
{
    case 1:
        with (TK_OBJ)
        {
            sub_state = 0;
        }
        if (g.cutscene_timer >= 80)
        {
            if (g.cutscene_timer >= 192 || g.cutscene_timer & 1)
            {
                with (TK_OBJ)
                {
                    counter = (counter + (g.cutscene_timer >= 192)) & 255;
                    if (f.quest_num == 1)
                    {
                        tri_can_draw = 1;
                    }
                    sub_state = 1;
                }
            }
        }
        if (!g.cutscene_timer)
        {
            with (BOSS_OBJ)
            {
                set_xy(id, global.pc.x, GROUND_Y - hh_);
            }
            var _DURATION = 64;
            p.Flash_Pal_timer = _DURATION;
            p.Flash_Bgr_timer = _DURATION;
            p.SpellFlash_PC_timer = _DURATION;
            g.cutscene_timer = 255;
            global.BackgroundColor_scene = p.C_MGN3;
            aud_play_sound(get_audio_theme_track("_Cast_Spell"));
            with (TK_OBJ)
            {
                sub_state = 0;
            }
            g.cutscene_part++;
        }
        break;
    case 2:
        if (p.Flash_Bgr_timer >= 1)
        {
            break;
        }
        var _PI_DEF = global.PI_MOB_PUR;
        with (BOSS_OBJ)
        {
            _PI_DEF = palidx_def;
        }
        var _pal = build_pal(p.C_BLK1, p.C_BLK1, p.C_BLK1, p.C_BLK1, p.C_BLK1, p.C_BLK1, p.C_BLK1, p.C_BLK1);
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(_PI_DEF), string_length(_pal), _pal));
        var _i = val(ds_map_find_value(global.dm_pi, "BGR_Count"), 1) - 1;
        while (_i >= 0)
        {
            var _pos = get_pal_pos(val(ds_map_find_value(global.dm_pi, "BGR" + string(_i + 1) + "_Palette" + "_Index"), global.PI_BGR1 + _i));
            change_pal(strReplaceAt(p.pal_rm_new, _pos, string_length(_pal), _pal));
            _i--;
        }
        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
        audio_stop_sound(Audio.mus_rm_inst);
        Audio.mus_rm_intr = 0;
        Audio.mus_rm_body = 0;
        g.cutscene_part++;
        break;
    case 3:
        with (BOSS_OBJ)
        {
            var _CUE = 128;
            if (g.cutscene_timer <= _CUE)
            {
                if (g.cutscene_timer == _CUE)
                {
                    set_xy(id, global.pc.x, GROUND_Y - hh_);
                    facing_dir = -1;
                    vspd = 252;
                    hspd = 19;
                    ogr = 2;
                    sub_state++;
                }
                updateX();
                updateY2(GRAV_ADD, TERMINAL_VELOCITY);
                if (yb >= GROUND_Y)
                {
                    g.cutscene_timer = 113;
                    GO_set_sprite(id, global.pc.sprite);
                    set_xy(id, x, GROUND_Y - hh_);
                    g.cutscene_part++;
                }
                behavior = global.pc.behavior_DAMAGE;
            }
        }
        break;
    case 4:
        if (g.cutscene_timer)
        {
            with (BOSS_OBJ)
            {
                behavior = global.pc.behavior_CROUCH;
                ShadowBoss_udp();
            }
        }
        if (g.cutscene_timer == 1)
        {
            with (BOSS_OBJ)
            {
                Boss_play_battle_music();
            }
        }
        if (!g.cutscene_timer)
        {
            g.pc_lock = 0;
            with (BOSS_OBJ)
            {
                sub_state++;
            }
            g.cutscene = 0;
            g.cutscene_part = 0;
            var _LEN = string_length(dk_spawn);
            var _SPAWN_IDX = string_copy(dk_spawn, _LEN - 1, 2);
            var _DATAKEY = string_copy(dk_spawn, 1, _LEN - 2);
            _DATAKEY += hex_str(str_hex(_SPAWN_IDX) + 1);
            with (GameObject_create(0, 0, 286, 1, _DATAKEY))
            {
                if (is_undefined(BOSS_SPAWN_DK) && !is_undefined(other.BOSS_SPAWN_DK))
                {
                    BOSS_SPAWN_DK = other.BOSS_SPAWN_DK;
                }
            }
            instance_destroy();
        }
        break;
}
