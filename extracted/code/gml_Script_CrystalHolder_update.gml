if (!counter)
{
    CrystalHolder_udp();
    exit;
}
if (Flash_timer)
{
    Flash_timer--;
    if (Flash_timer)
    {
        midtone_colorID_cur = ds_list_find_value(dl_COLOR_ID, Flash_timer & 3);
    }
    else
    {
        midtone_colorID_cur = midtone_colorID_DEF;
    }
    change_pal(strReplaceAt(p.pal_rm_new, midtone_PALDATA_POS, global.PAL_CHAR_PER_COLOR, midtone_colorID_cur));
}
CrystalHolder_udp();
switch (counter)
{
    case 1:
        if (ocs)
        {
            break;
        }
        GOB_body_collide_pc_body_1a();
        if (cs & 16 && !global.pc.ogr)
        {
            g.pc_lock = 16777215;
            PC_set_behavior(global.pc.behavior_IDLE);
            set_xlyt(id, xl, global.pc.yt);
            f.crystals |= (1 << (DUNGEON_NUM - 1));
            aud_play_sound(get_audio_theme_track("_Sword_Beam"));
            audio_group_stop_all(1);
            Audio.can_play_mus_rm_body = 0;
            Audio.can_play_boss_music = 0;
            counter++;
        }
        break;
    case 2:
        set_xy(id, x, y - 1);
        if (yt <= spawn_yt)
        {
            set_xlyt(id, xl, spawn_yt);
            Flash_timer = Flash_DUR;
            global.pc.hspd = 0;
            aud_play_sound(get_audio_theme_track("_StrikeSolid"));
            aud_play_sound(Fanfare_MUSIC, -1, 0, -1, Fanfare_THEME);
            counter++;
        }
        canDrawCrystal = yt;
        break;
    case 3:
        if (fanfare_failsafe_timer)
        {
            fanfare_failsafe_timer--;
        }
        if (!fanfare_failsafe_timer || !audio_is_playing(Fanfare_MUSIC))
        {
            g.StatRestore_timer_mp = get_stat_max("_Magic");
            g.StatRestore_timer_hp = get_stat_max("_Heart");
            counter++;
        }
        break;
    case 4:
        if (!g.StatRestore_timer_mp && !g.StatRestore_timer_hp)
        {
            g.pc_lock = 0;
            f.xpPending = f.xpNext - f.xp;
            Audio.can_play_mus_rm_body = 1;
            counter = 0;
        }
        break;
}
