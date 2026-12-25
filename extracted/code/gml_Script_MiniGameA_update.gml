switch (sub_state)
{
    case ST_SUB1_PRE1:
        points = 0;
        if (pc_is_fairy() || pc_is_cucco())
        {
            g.spells_active &= -9;
            var _DURATION = p.SpellFlash_DURATION1;
            p.Flash_Pal_timer = _DURATION;
            p.SpellFlash_PC_timer = _DURATION;
        }
        if (!global.pc.ogr)
        {
            with (global.pc)
            {
                set_xy(id, x, yb - (16 >> pc_is_cucco()));
            }
            g.pc_lock = 16777215;
            sub_state = ST_SUB1_PRE2;
        }
        break;
    case ST_SUB1_PRE2:
        g.pc_lock = 16777215;
        global.pc.WalkTo_active = 1;
        global.pc.WalkTo_x = PC_START_GAME_X;
        global.pc.WalkTo_hspd_max = global.pc.HSPD_MAX1;
        if (global.pc.x == PC_START_GAME_X)
        {
            global.pc.WalkTo_active = 0;
            global.pc.hspd = 0;
            global.pc.attack_phase = 0;
            g.pc_lock = 16777215 ^ pc_allow;
            set_camera_xy(x - viewW_(), viewYT());
            g.view_lock = 3 | g.view_lock_rm;
            timer = 1;
            sub_state = ST_SUB1_PRE3;
        }
        break;
    case ST_SUB1_PRE3:
        if (timer)
        {
            timer--;
            break;
        }
        aud_play_sound(SND_GAME_START);
        audio_group_stop_all(1);
        Audio.can_play_mus_rm_body = 0;
        Audio.can_play_boss_music = 0;
        timer = round(audio_sound_length(SND_GAME_START) * room_speed);
        timer += 2;
        sub_state = ST_SUB1_PRE4;
        break;
    case ST_SUB1_PRE4:
        if (timer)
        {
            timer--;
        }
        if (timer && audio_is_playing(SND_GAME_START))
        {
            break;
        }
        timer = 0;
        aud_play_sound(MUS_GAME_PLAY, Audio.PRIORITY_TOP, 1, -1, MUS_GAME_THEME);
        tmr_next = DUR_DELAY_FIRST;
        sub_state = ST_SUB1_PLY1;
        break;
    case ST_SUB1_PLY1:
        points_can_draw = 1;
        if (tmr_next)
        {
            tmr_next--;
            break;
        }
        seq_idx++;
        if (seq_idx < ds_grid_width(dg_SEQ))
        {
            switch (ver)
            {
                case 1:
                    var _DIR = sign_(ds_grid_get(dg_SEQ, seq_idx, 1));
                    var _XL = viewXC();
                    _XL += ((viewW_() + (TARGET_W >> 1)) * -_DIR);
                    _XL -= (TARGET_W >> 1);
                    _XL += _DIR;
                    var _YT = ds_grid_get(dg_SEQ, seq_idx, 2);
                    var _HSPD = ds_grid_get(dg_SEQ, seq_idx, 3);
                    var _VSPD = ds_grid_get(dg_SEQ, seq_idx, 4);
                    ds_grid_set(dg_SEQ, seq_idx, 0, GameObject_create(_XL, _YT, TARGET_OBJ, TARGET_VER, -1, global.PI_MOB_PUR));
                    with (ds_grid_get(dg_SEQ, seq_idx, 0))
                    {
                        hspd = (_HSPD * _DIR) & 255;
                        vspd = _VSPD;
                        source_inst = other.id;
                        set_hspd_dir();
                        hspd_dir_spawn = hspd_dir;
                        facing_dir = hspd_dir;
                        if (!ds_list_size(dl_sprites))
                        {
                            ds_list_add(dl_sprites, 228);
                            ds_list_add(dl_sprites, 229);
                        }
                        TARGET_NUM = other.seq_idx + 1;
                    }
                    break;
                case 2:
                    var _DIR = ds_grid_get(dg_SEQ, seq_idx, 1);
                    var _PAD = 5;
                    var _XL = (ds_grid_get(dg_SEQ, seq_idx, 2) + _PAD) << 3;
                    _XL = x + (_XL * _DIR);
                    _XL -= 8;
                    var _YT = 216;
                    var _HSPD = (ds_grid_get(dg_SEQ, seq_idx, 3) * -_DIR) & 255;
                    var _VSPD = ds_grid_get(dg_SEQ, seq_idx, 4);
                    ds_grid_set(dg_SEQ, seq_idx, 0, GameObject_create(_XL, _YT, TARGET_OBJ, TARGET_VER));
                    with (ds_grid_get(dg_SEQ, seq_idx, 0))
                    {
                        hspd = _HSPD;
                        vspd = _VSPD;
                        source_inst = other.id;
                        set_hspd_dir();
                        hspd_dir_spawn = hspd_dir;
                        facing_dir = hspd_dir;
                        ds_list_set(dl_sprites, 1, 91);
                        ds_list_set(dl_sprites, 0, 90);
                        TARGET_NUM = other.seq_idx + 1;
                    }
                    break;
                case 3:
                    break;
            }
            tmr_next = ds_grid_get(dg_SEQ, seq_idx, 5);
        }
        else
        {
            sub_state = ST_SUB1_PLY2;
        }
        break;
    case ST_SUB1_PLY2:
        points_can_draw = 1;
        var _i = ds_grid_width(dg_SEQ) - 1;
        while (_i >= 0)
        {
            var _inst = ds_grid_get(dg_SEQ, _i, 0);
            if (!is_undefined(_inst) && instance_exists(_inst) && !_inst.target_hit && isVal(_inst.behavior, _inst.BVR_STRT, _inst.BVR_VULN))
            {
                exit;
            }
            _i--;
        }
        timer = 8;
        sub_state = ST_SUB1_PST1;
        break;
    case ST_SUB1_PST1:
        points_can_draw = 1;
        if (timer)
        {
            timer--;
            break;
        }
        aud_play_sound(SND_GAME_DONE);
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        audio_group_stop_all(1);
        timer = round(audio_sound_length(SND_GAME_DONE) * room_speed);
        timer += 2;
        sub_state = ST_SUB1_PST2;
        break;
    case ST_SUB1_PST2:
        points_can_draw = 1;
        if (timer)
        {
            timer--;
        }
        if (timer && audio_is_playing(SND_GAME_DONE))
        {
            break;
        }
        timer = 0;
        timer = 16;
        sub_state = ST_SUB1_PST3;
        break;
    case ST_SUB1_PST3:
        points_can_draw = 1;
        if (timer)
        {
            timer--;
            break;
        }
        Audio.can_play_mus_rm_body = 1;
        timer = 4;
        sub_state = ST_SUB1_NPC1;
        break;
    case ST_SUB1_NPC1:
        points_can_draw = 1;
        if (timer)
        {
            timer--;
            break;
        }
        if (g.gui_state == g.gui_state_NONE)
        {
            sub_state = ST_SUB1_END1;
        }
        break;
    case ST_SUB1_END1:
        with (Target)
        {
            state = 0;
            if (g.mod_destroy_go_on_death && !state)
            {
                GO_destroy_1a();
            }
        }
        g.view_lock &= -4;
        g.view_lock |= g.view_lock_rm;
        g.pc_lock = 0;
        state = 0;
        instance_destroy();
        break;
}
