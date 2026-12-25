with (argument0)
{
    if (!timer)
    {
        if (!drop_item_obj)
        {
            timer = g.XP_RISE_DURATION;
        }
        g.ScreenShake_timer = 0;
        g.ScreenShake_strength_x = 0;
        g.ScreenShake_strength_y = 0;
        state = state_DROP;
        exit;
    }
    if (is_ancestor(object_index, 25))
    {
        if (timer == g.BOSS_DEATH_FLASH_CUE)
        {
            var _DURATION = g.BOSS_DEATH_FLASH_CUE;
            p.Flash_Pal_timer = _DURATION;
            p.SpellFlash_PC_timer = _DURATION;
            p.Flash_Bgr_timer2 = _DURATION;
            aud_play_sound(get_audio_theme_track("_Boss_Explode"));
        }
        g.ScreenShake_timer = 0;
        g.ScreenShake_strength_x = 0;
        g.ScreenShake_strength_y = 0;
        if (g.mod_ScreenShake && timer < (g.BOSS_DEATH_FLASH_CUE - 8) && timer & 1 && timer > 15)
        {
            var _ADD = (timer & 15) == 1;
            g.ScreenShake_timer = 1;
            g.ScreenShake_strength_x = 2 + _ADD;
            g.ScreenShake_strength_y = 2 + _ADD;
        }
        if (timer >= g.BOSS_DEATH_FLASH_CUE)
        {
            update_EF11();
        }
        if (g.mod_BossExplosionsCenteredOnBoss)
        {
            if (!(g.counter1 & 1) && avail_uidx_goc(32) != -1)
            {
                var _XL = ((x - 8) + (ds_list_find_value(g.dl_RandomOG, 2 + update_idx) & 15)) - 8;
                var _YT = ((y - 16) + (ds_list_find_value(g.dl_RandomOG, 1 + update_idx) & 31)) - 7;
                GOC1_create(_XL, _YT, facing_dir, 249, 1, id);
            }
        }
        else if (!(g.counter1 & 1) && avail_uidx_goc(32) != -1)
        {
            var _XL = (xl + (ds_list_find_value(g.dl_RandomOG, 2 + update_idx) & 15)) - 8;
            var _YT = (yt + (ds_list_find_value(g.dl_RandomOG, 1 + update_idx) & 31)) - 7;
            GOC1_create(_XL, _YT, facing_dir, 249, 1, id);
        }
        exit;
    }
    explosion_count = max(hh >> 4, 1);
    explosion_y = (drawY - sprite_get_yoffset(sprite)) + 8;
    var _C1 = timer >= 24;
    if (_C1)
    {
        stun_timer = timer;
    }
    update_EF11();
    stun_timer = 0;
    can_draw_self = _C1;
    explosion_can_draw_self = 1;
    if (timer >= 8 && timer <= 23)
    {
        explosion_sprite = 379;
    }
    else
    {
        explosion_sprite = 377;
    }
    explosion_yscale = sign_(g.counter1 & 4);
}
