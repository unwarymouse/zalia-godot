GOB_update_2();
if (counter)
{
    counter++;
    if (counter >= 18)
    {
        if (avail_uidx_goc(32) != -1)
        {
            with (GOC1_create(xl, (yt + 16) - 3, global.pc.xScale, 229))
            {
                state = state_EXPLODE;
                disintegrate_counter = 240;
            }
        }
        g.pc_lock = 0;
        switch (respawn_type)
        {
            default:
                if (!is_undefined(dk_spawn))
                {
                    ds_map_set(f.dm_openedLocks, dk_spawn, 1);
                }
                break;
            case 1:
                if (!is_undefined(dk_spawn))
                {
                    ds_map_set(g.dm_spawn, dk_spawn + "_Spawn_Permission", 1);
                }
                break;
        }
        state = 0;
    }
    exit;
}
global.pc.colliding_locked_door = 0;
if (cs & 16)
{
    if (!pc_is_fairy())
    {
        pushback_pc_and_go(id);
    }
    if (x < global.pc.x)
    {
        global.pc.colliding_locked_door = 2;
    }
    else
    {
        global.pc.colliding_locked_door = 1;
    }
    facing_dir = dir_to_pc(id);
}
else if (isVal(ver, 1, 2))
{
    exit;
}
switch (ver)
{
    case 1:
        var _qual = 0;
        if (f.items & 4194304)
        {
            _qual = 1;
        }
        else if (f.key_count)
        {
            var _DATAKEY = "_Dungeon" + hex_str(g.dungeon_num);
            var _COUNT = val(ds_map_find_value(g.dm_spawn, _DATAKEY + "_Key" + "_Count"));
            for (var _i = 0; _i < _COUNT; _i++)
            {
                var _key_id = "_KEY" + hex_str(g.dungeon_num) + hex_str(_i + 1);
                if (val(ds_map_find_value(f.dm_keys, _key_id + "_Acquired")) && !val(ds_map_find_value(f.dm_keys, _key_id + "_Used")))
                {
                    ds_map_set(f.dm_keys, _key_id + "_Used", 1);
                    f.key_count = get_key_count(g.dungeon_num);
                    _qual = 1;
                    break;
                }
            }
        }
        if (_qual)
        {
            counter = 1;
        }
        break;
    case 2:
        var _C1 = switch_side == 3 || (switch_side == 1 && x < global.pc.x) || (switch_side == 2 && x >= global.pc.x);
        if (_C1 && global.pc.cs & 4)
        {
            counter = 1;
        }
        break;
    case 3:
        if (counter == -1)
        {
            counter = 1;
        }
        break;
}
if (!counter)
{
    exit;
}
if (cs & 16)
{
    global.pc.hspd = 0;
    global.pc.vspd = 0;
    g.pc_lock = 16777215;
}
switch (respawn_type)
{
    default:
        if (!is_undefined(dk_spawn))
        {
            ds_map_set(f.dm_openedLocks, dk_spawn, 1);
        }
        break;
    case 1:
        if (!is_undefined(dk_spawn))
        {
            ds_map_set(g.dm_spawn, dk_spawn + "_Spawn_Permission", 1);
        }
        break;
}
aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
