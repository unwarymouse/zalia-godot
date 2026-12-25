can_draw_self = 1;
switch (sub_state)
{
    case SUB_STATE_SEQU:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        Challenge_SpellSequenceA_update_1a();
        if (sub_state == SUB_STATE_CMPL1)
        {
            ds_map_set(f.dm_challenges, challenge_id + "_Complete", 1);
        }
        break;
    case SUB_STATE_CMPL1:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        aud_play_sound(get_audio_theme_track("_Secret"));
        sub_state = SUB_STATE_CMPL2;
        break;
    case SUB_STATE_CMPL2:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        can_draw_self = 0;
        aud_play_sound(get_audio_theme_track("_EnemyDeath"));
        aud_play_sound(get_audio_theme_track("_BlockBreak"));
        sub_state = SUB_STATE_CMPL3;
        break;
    case SUB_STATE_CMPL3:
        if (timer)
        {
            timer--;
        }
        if (timer)
        {
            break;
        }
        for (var _i = 0; _i < 4; _i++)
        {
            var _x = xl + ((_i & 1) << 3);
            var _y = yt + ((_i > 1) << 3);
            tile_change_1a(0, _x, _y, -1, 0, 0);
        }
        instance_destroy();
        break;
}
