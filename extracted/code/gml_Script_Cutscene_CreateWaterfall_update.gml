switch (sub_state)
{
    case SUB_STATE_CHECK0:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        var _spawned = 0;
        with (Enemy)
        {
            if (state)
            {
                _spawned = 1;
                break;
            }
        }
        if (!_spawned)
        {
            break;
        }
        with (TyellManager)
        {
            ds_list_add(other.dl_Tyell_SPAWN_DK, dk_spawn);
        }
        with (Tyell)
        {
            ds_list_add(other.dl_Tyell_SPAWN_DK, dk_spawn);
        }
        timer = 0;
        sub_state = SUB_STATE_CHECK1;
        break;
    case SUB_STATE_CHECK1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        var _complete = 1;
        with (Enemy)
        {
            if (state)
            {
                if (is_ancestor(object_index, 93))
                {
                    _complete = 0;
                    break;
                }
                if (react_sword)
                {
                    var _vulnerability = (react_sword >> 0) & 255;
                    var _SOLID = (react_sword >> 8) & 255;
                    var _ATK_BITS = 3;
                    if (f.skills & 1)
                    {
                        _ATK_BITS |= 4;
                    }
                    if (f.skills & 2)
                    {
                        _ATK_BITS |= 8;
                    }
                    if (f.items & 32768)
                    {
                        _vulnerability |= _SOLID;
                    }
                    else
                    {
                        _vulnerability &= ~_SOLID;
                    }
                    _vulnerability &= _ATK_BITS;
                    if (_vulnerability)
                    {
                        _complete = 0;
                        break;
                    }
                }
                if (react_proj & 1 || (react_proj & 2 && f.spells & 16))
                {
                    _complete = 0;
                    break;
                }
                if (f.spells & 32 && projectile)
                {
                    var _PROJ_OBJVER = object_get_name(projectile) + hex_str(projectile_ver);
                    if (val(ds_map_find_value(g.dm_go_prop, _PROJ_OBJVER + "_ReactShield")) & 4)
                    {
                        var _ENEMY_OBJVER = object_get_name(object_index) + hex_str(ver);
                        if (val(ds_map_find_value(g.dm_go_prop, _ENEMY_OBJVER + "_REFLECT" + "_Vulnerable" + _PROJ_OBJVER)))
                        {
                            _complete = 0;
                            break;
                        }
                    }
                }
            }
        }
        if (_complete)
        {
            ds_map_set(f.dm_quests, "_Nabooru_Quest_Complete", 1);
            var _i = ds_list_size(dl_Tyell_SPAWN_DK) - 1;
            while (_i >= 0)
            {
                var _spawn_dk = ds_list_find_value(dl_Tyell_SPAWN_DK, _i);
                ds_map_set(g.dm_spawn, _spawn_dk + "_Spawn_Permission", 0);
                _i--;
            }
            g.pc_lock = 16777215;
            timer = 0;
            sub_state = SUB_STATE_ACTV0;
        }
        break;
    case SUB_STATE_ACTV0:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        Cutscene_CreateWaterfall_update_1a(Blocks1_CLM << 3, Blocks1_ROW << 3, Blocks1_CLMS * BlockTile_CLMS, Blocks1_TILE_COUNT);
        aud_play_combo1(3);
        with (LoDoA)
        {
            if (!counter)
            {
                counter = -1;
            }
        }
        timer = DUR2;
        sub_state = SUB_STATE_ACTV1;
        break;
    case SUB_STATE_ACTV1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        if ((g.counter1 & 7) == 7)
        {
            aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
            timer = 0;
            sub_state = SUB_STATE_ACTV2;
        }
        break;
    case SUB_STATE_ACTV2:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        if (rows_added >= 13 && AquiferWater_yoff < AquiferWater_yoff_MAX && !(g.counter1 & AquiferWater_Rise_SPEED))
        {
            AquiferWater_yoff++;
            tile_layer_shift(AquiferWater_DEPTH, 0, -1);
        }
        if (!(g.counter1 & 7) && rows_added < ROWS)
        {
            rows_added++;
        }
        if (rows_added >= ROWS)
        {
            tile_layer_show(Waterfall_DEPTH);
        }
        if (rows_added >= ROWS && AquiferWater_yoff >= AquiferWater_yoff_MAX)
        {
            timer = 0;
            sub_state = SUB_STATE_DONE;
        }
        break;
    case SUB_STATE_ACTV3:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = SUB_STATE_DONE;
        break;
    case SUB_STATE_DONE:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        g.pc_lock = 0;
        instance_destroy();
        break;
}
