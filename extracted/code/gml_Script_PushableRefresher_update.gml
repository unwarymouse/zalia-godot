switch (sub_state)
{
    case sub_state_IDLE:
        if (timer)
        {
            break;
        }
        Pushable_inst = -4;
        GOB_body_collide_pc_sword();
        if (cs & 32)
        {
            if (!is_undefined(Pushable_SPAWN_DATAKEY))
            {
                with (PushA)
                {
                    if (!is_undefined(dk_spawn) && dk_spawn == other.Pushable_SPAWN_DATAKEY)
                    {
                        other.Pushable_inst = id;
                        destroy_Pushable(id, 1);
                        break;
                    }
                }
                ds_map_set(f.dm_quests, Pushable_SPAWN_DATAKEY + "_Rm", val(ds_map_find_value(g.dm_spawn, Pushable_SPAWN_DATAKEY + "_Rm" + "_Name"), g.rm_name));
                ds_map_set(f.dm_quests, Pushable_SPAWN_DATAKEY + "_XL", val(ds_map_find_value(g.dm_spawn, Pushable_SPAWN_DATAKEY + "_x")));
                ds_map_set(f.dm_quests, Pushable_SPAWN_DATAKEY + "_YT", val(ds_map_find_value(g.dm_spawn, Pushable_SPAWN_DATAKEY + "_y")));
            }
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            timer = DURATION1;
            sub_state = sub_state_TRIGGERED;
        }
        break;
    case sub_state_TRIGGERED:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_SPAWNING;
        break;
    case sub_state_SPAWNING:
        if (timer)
        {
            break;
        }
        if (!Pushable_inst || !instance_exists(Pushable_inst))
        {
            if (!is_undefined(Pushable_SPAWN_DATAKEY))
            {
                var _XL = 184;
                var _YT = viewYT() - sprite_get_height(g.Pushable_SPR2);
                ds_map_set(f.dm_quests, Pushable_SPAWN_DATAKEY + "_XL", _XL);
                ds_map_set(f.dm_quests, Pushable_SPAWN_DATAKEY + "_YT", _YT);
                var _VER = val(ds_map_find_value(g.dm_spawn, Pushable_SPAWN_DATAKEY + "_Version"), 3);
                GameObject_create(_XL, _YT, 213, _VER, Pushable_SPAWN_DATAKEY);
            }
            timer = DURATION2;
            sub_state = sub_state_COOLDOWN;
        }
        break;
    case sub_state_COOLDOWN:
        if (timer)
        {
            break;
        }
        timer = 0;
        sub_state = sub_state_IDLE;
        break;
}
