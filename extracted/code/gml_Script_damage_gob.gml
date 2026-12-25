with (argument0)
{
    if (is_ancestor_(object_index, 151, 203, 200))
    {
        exit;
    }
    stun_timer = STUN_DURATION1;
    var _HP_PREV = hp;
    hp -= argument1;
    if (hp <= 0)
    {
        hspd_pushback = 0;
        update_kill_count();
        aud_play_sound(get_audio_theme_track("_EnemyDeath"));
        timer = explosion_DURATION1;
        state = state_EXPLODE;
    }
    else if (global.pc.behavior != global.pc.behavior_STAB_DOWN)
    {
        if (argument2)
        {
            pushback_pc_and_go(id, 0);
        }
        else
        {
            pushback_pc_and_go(id);
        }
    }
    if (g.mod_BossHPBarFlash && is_ancestor(object_index, 25))
    {
        HPBar_timer = stun_timer;
    }
    aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
}
