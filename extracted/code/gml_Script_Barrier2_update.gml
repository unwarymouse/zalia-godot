Barrier2_udp();
switch (sub_state)
{
    case sub_state_IDLE1:
        if (timer)
        {
            break;
        }
        if (f.quest_num == 1)
        {
            break;
        }
        if (abs(global.pc.x - Blocks_XC) <= Activate_DIST && !global.pc.ogr)
        {
            g.pc_lock = 16777215;
            g.StatRestore_timer_mp = get_stat_max("_Magic");
            g.StatRestore_timer_hp = get_stat_max("_Heart");
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            Audio.can_play_boss_music = 0;
            aud_play_sound(Activate_SOUND, -1, 0, -1, Activate_SOUND_THEME);
            timer = round(audio_sound_length(Activate_SOUND) * room_speed);
            timer += 2;
            sub_state = sub_state_ACTIVATING;
        }
        break;
    case sub_state_ACTIVATING:
        PC_set_behavior(PC_HOLD_BEHAVIOR);
        if (timer && audio_is_playing(Activate_SOUND))
        {
            break;
        }
        timer = 0;
        var _i = irandom(Blocks_COUNT - 1);
        ds_grid_set(dg_Blocks, _i, 0, 2);
        ds_grid_set(dg_Blocks, _i, 1, Blocks_DUR1);
        timer = 0;
        sub_state = sub_state_REMOVING;
        break;
    case sub_state_REMOVING:
        if (timer)
        {
            break;
        }
        var _complete = 1;
        var _dl_remaining = ds_list_create();
        for (var _i = 0; _i < Blocks_COUNT; _i++)
        {
            if (!ds_grid_get(dg_Blocks, _i, 1))
            {
                continue;
            }
            _complete = 0;
            ds_grid_set_post(dg_Blocks, _i, 1, ds_grid_get(dg_Blocks, _i, 1) - 1);
            if (ds_grid_get(dg_Blocks, _i, 1) == Blocks_CUE2)
            {
                for (var _j = 0; _j < Blocks_COUNT; _j++)
                {
                    if (ds_grid_get(dg_Blocks, _j, 0) != 1)
                    {
                        continue;
                    }
                    ds_list_add(_dl_remaining, _j);
                }
                if (ds_list_size(_dl_remaining))
                {
                    ds_list_shuffle(_dl_remaining);
                    var _idx = ds_list_find_value(_dl_remaining, 0);
                    ds_list_clear(_dl_remaining);
                    if (ds_grid_get(dg_Blocks, _idx, 0) == 1)
                    {
                        ds_grid_set(dg_Blocks, _idx, 0, 2);
                        ds_grid_set(dg_Blocks, _idx, 1, Blocks_DUR1);
                        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                    }
                }
            }
            else if (!ds_grid_get(dg_Blocks, _i, 1))
            {
                ds_grid_set(dg_Blocks, _i, 0, 0);
            }
        }
        ds_list_destroy(_dl_remaining);
        _dl_remaining = undefined;
        if (_complete)
        {
            var _CLM = Blocks_XL >> 3;
            var _ROW = Blocks_YT >> 3;
            var _clms = Blocks_CLMS << 1;
            var _rows = Blocks_ROWS << 1;
            var _i = (_clms * _rows) - 1;
            while (_i >= 0)
            {
                var _clm = _CLM + (_i % _clms);
                var _row = _ROW + (_i div _clms);
                ds_grid_set(global.dg_solid, _clm, _row, 0);
                _i--;
            }
            ds_map_set(f.dm_quests, Barrier1_SCENE_NAME + "_Barrier" + "_State", 1);
            g.pc_lock = 0;
            PC_set_behavior(global.pc.behavior_IDLE);
            Audio.can_play_mus_rm_body = 1;
            timer = 0;
            sub_state = sub_state_IDLE2;
        }
        break;
    case sub_state_IDLE2:
        if (timer)
        {
            break;
        }
        break;
}
