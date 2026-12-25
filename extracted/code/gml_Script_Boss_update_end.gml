if (g.view_lock_boss && pending_death && !stun_timer)
{
    despawn_all_goc();
    aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
    audio_group_stop_all(1);
    Audio.can_play_mus_rm_body = 0;
    Audio.can_play_boss_music = 0;
    state = state_EXPLODE;
    for (var _i = 31; _i >= 0; _i--)
    {
        if (!(ds_list_find_value(g.go_mgr.dl_gob1, _i) + 1))
        {
            continue;
        }
        with (ds_list_find_value(g.go_mgr.dl_gob1, _i))
        {
            if (state == state_NORMAL)
            {
                damage_gob(id, max(hp, 0), 0);
            }
        }
    }
    with (Spawner)
    {
        if (state == state_NORMAL)
        {
            damage_gob(id, max(hp, 0), 0);
        }
    }
}
