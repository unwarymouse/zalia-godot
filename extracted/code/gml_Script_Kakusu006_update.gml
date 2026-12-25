if (sub_state_timer)
{
    sub_state_timer--;
}
switch (sub_state)
{
    case SUB_STATE_CHLG_1A:
        if (sub_state_timer)
        {
            break;
        }
        update_body_hb_1a();
        GOB_body_collide_pc_sword();
        if (!(cs & 32))
        {
            break;
        }
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        state = state_NORMAL;
        sub_state = SUB_STATE_CHLG_1B;
        break;
    case SUB_STATE_CHLG_1B:
        if (sub_state_timer)
        {
            break;
        }
        facing_dir = -1;
        hspd = (hspd_jump * facing_dir) & 255;
        vspd = VSPD_REVEAL;
        ogr = 1;
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
        aud_play_sound(SND_REVEAL);
        sub_state = SUB_STATE_ACTV;
        break;
    case SUB_STATE_ACTV:
        if (sub_state_timer)
        {
            break;
        }
        Kakusu_update();
        break;
}
