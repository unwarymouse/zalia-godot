update_EF11();
if (stun_timer)
{
    if (inRange(stun_timer, 1, DELAY_EXPL) && !(stun_timer & 7))
    {
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
    }
    if (stun_timer == 1)
    {
        damage_gob(id, max(hp, 0), 0);
    }
    exit;
}
var _alive_cnt = EYE_CNT;
for (var _i = 0; _i < EYE_CNT; _i++)
{
    _alive_cnt -= (ds_list_find_value(dl_tmr_revive, _i) > 0);
}
if (!_alive_cnt)
{
    stun_timer = DELAY_EXPL;
    stun_timer += 33;
    exit;
}
eye_hit = 0;
for (var _i = 0; _i < EYE_CNT; _i++)
{
    ds_list_set(dl_xscale, _i, sign_(~_i & 1));
    ds_list_set(dl_xx, _i, x - (EYE_W >> 1));
    ds_list_set(dl_xx, _i, ds_list_find_value(dl_xx, _i) + (ds_list_find_value(dl_xscale, _i) * (xScale == ds_list_find_value(dl_xscale, _i))));
    ds_list_set(dl_yy, _i, EYE_BASE_Y + (EYE_SPACING * _i));
    if (ds_list_find_value(dl_xscale, _i))
    {
        ds_list_set(dl_hb_x, _i, (ds_list_find_value(dl_xx, _i) - EYE_HB_XOFF) + (EYE_W - EYE_HB_W));
    }
    else
    {
        ds_list_set(dl_hb_x, _i, ds_list_find_value(dl_xx, _i) + EYE_HB_XOFF);
    }
    ds_list_set(dl_hb_y, _i, ds_list_find_value(dl_yy, _i) + EYE_HB_YOFF);
    if (!ds_list_find_value(dl_tmr_revive, _i) && collide_pc_sword(ds_list_find_value(dl_hb_x, _i), ds_list_find_value(dl_hb_y, _i), EYE_HB_W, EYE_HB_H))
    {
        eye_hit = 1;
        if (revive_type == 2)
        {
            ds_list_set(dl_tmr_revive, _i, REVIVE_DELAY_0);
        }
        else
        {
            ds_list_set(dl_tmr_revive, _i, REVIVE_DELAY_1);
        }
        if (global.pc.behavior == global.pc.behavior_STAB_DOWN)
        {
            PC_set_bounce();
        }
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
    }
    if (ds_list_find_value(dl_tmr_revive, _i))
    {
        ds_list_set_post(dl_tmr_revive, _i, ds_list_find_value(dl_tmr_revive, _i) - 1);
    }
    if (revive_type == 2 && !global.pc.attack_phase)
    {
        ds_list_set(dl_tmr_revive, _i, 0);
    }
}
BodyHB_can_draw = 1;
if (collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
{
    if (global.pc.behavior == global.pc.behavior_STAB_DOWN)
    {
        PC_set_bounce();
    }
    else
    {
        pushback_pc_and_go(id, 8, 0);
    }
    if (!eye_hit)
    {
        if (!audio_is_playing(SND_HIT_EYE) && !audio_is_playing(SND_HIT_BDY))
        {
            aud_play_sound(SND_HIT_BDY);
        }
    }
}
else
{
    GOB_body_collide_pc_body_1a();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
}
