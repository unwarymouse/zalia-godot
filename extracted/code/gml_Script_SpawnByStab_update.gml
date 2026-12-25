var _can_spawn_jar = 0;
switch (behavior)
{
    case 0:
        if (ocs)
        {
            break;
        }
        if (g.mod_SpawnByStab_Block)
        {
            BodyHB_can_draw = 1;
            if (IS_BREAK_BLOCK)
            {
                if (!global.pc.SwordHB_collidable || !(f.items & 2) || !pointInRect(global.pc.SCS_x, global.pc.SCS_y, (xl >> 3) << 3, (yt >> 3) << 3, 16, 16))
                {
                    break;
                }
            }
            else
            {
                GOB_body_collide_pc_sword();
                if (!(cs & 32))
                {
                    break;
                }
            }
        }
        else
        {
            GOB_body_collide_pc_sword();
            BodyHB_can_draw = 1;
            var _colliding = cs & 32;
            if (!_colliding && ver == 1 && global.pc.SwordHB_collidable)
            {
                _colliding = pointInRect(global.pc.SCS_x, global.pc.SCS_y, (xl >> 3) << 3, (yt >> 3) << 3, 16, 16);
            }
            if (!_colliding)
            {
                break;
            }
        }
        stun_timer = 0;
        behavior = BVR_STBD;
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        break;
    case BVR_STBD:
        switch (ver)
        {
            case 1:
                _can_spawn_jar = 1;
                break;
            case 2:
                var _MOD = g.mod_SpawnByStab_DungeonEntrance;
                if ((_MOD && irandom(99) > 14) || (!_MOD && rand() < 128))
                {
                    _can_spawn_jar = 1;
                }
                else
                {
                    var _obj = 71;
                    var _ver = 2;
                    if (g.area_name == "_PalcG_")
                    {
                        _obj = 60;
                        _ver = 1;
                    }
                    spawned_inst = GameObject_create(xl + 3, yt, _obj, _ver);
                    with (spawned_inst)
                    {
                        HP_IDX = 13;
                        hp = ds_list_find_value(g.dl_HP, HP_IDX);
                        counter = 17;
                        facing_dir = other.facing_dir;
                        hspd = other.hspd;
                        stun_timer = 8;
                        cs = other.cs;
                        RESPAWN_TYPE = 0;
                        respawn_type = RESPAWN_TYPE;
                        SpawnByStab_inst = other.id;
                    }
                }
                break;
        }
        behavior = BVR_AFTR;
        break;
    case BVR_AFTR:
        if (!g.mod_destroy_go_on_death)
        {
            if (!(spawned_inst + 1))
            {
                state = 0;
                exit;
            }
            if (is_ancestor(spawned_inst.object_index, 151) && spawned_inst.cs & 32 && !spawned_inst.state)
            {
                behavior = BVR_CFRM;
                break;
            }
            if (is_ancestor(spawned_inst.object_index, 24) && spawned_inst.state == spawned_inst.state_EXPLODE)
            {
                behavior = BVR_CFRM;
                break;
            }
        }
        break;
    case BVR_CFRM:
        if (!g.mod_destroy_go_on_death)
        {
            if (is_undefined(spawned_inst) || !instance_exists(spawned_inst) || !spawned_inst.state)
            {
                state = 0;
                exit;
            }
        }
        break;
}
if (_can_spawn_jar)
{
    spawned_inst = GameObject_create(xl + 3, yt, 190, 1);
    with (spawned_inst)
    {
        hp = 0;
        facing_dir = 1;
        hspd = other.hspd;
        stun_timer = 24;
        cs = other.cs;
        RESPAWN_TYPE = 0;
        respawn_type = RESPAWN_TYPE;
        SpawnByStab_inst = other.id;
    }
}
