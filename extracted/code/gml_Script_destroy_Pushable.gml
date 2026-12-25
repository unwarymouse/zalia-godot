var _RESET_TO_ORIGINAL_SPAWN = 0;
if (argument_count > 1)
{
    _RESET_TO_ORIGINAL_SPAWN = argument[1];
}
with (argument[0])
{
    if (_RESET_TO_ORIGINAL_SPAWN && !is_undefined(dk_spawn))
    {
        ds_map_set(f.dm_quests, dk_spawn + "_Rm", val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Rm" + "_Name"), g.rm_name));
        ds_map_set(f.dm_quests, dk_spawn + "_XL", val(ds_map_find_value(g.dm_spawn, dk_spawn + "_x"), (xl >> 3) << 3));
        ds_map_set(f.dm_quests, dk_spawn + "_YT", val(ds_map_find_value(g.dm_spawn, dk_spawn + "_y"), (yt >> 3) << 3));
    }
    moving_dir = 0;
    vspd = 0;
    stun_timer = STUN_DURATION1;
    aud_play_sound(get_audio_theme_track("_EnemyDeath"));
    timer = explosion_DURATION1;
    state = state_EXPLODE;
}
