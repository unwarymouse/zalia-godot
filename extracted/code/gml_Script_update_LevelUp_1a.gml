if (g.level_up_idx == OPTION_CANCEL)
{
    update_LevelUp_1b(get_xp_next(0) > f.xpNext, get_xp_next(1) > f.xpNext, get_xp_next(2) > f.xpNext);
    exit;
}
f.xp -= get_xp_next(g.level_up_idx);
switch (g.level_up_idx)
{
    case 0:
        if (f.level_atk < 9)
        {
            f.level_atk++;
        }
        else
        {
            lives = clamp(lives + 1, 1, f.LIVES_MAX);
        }
        break;
    case 1:
        if (f.level_mag < 9)
        {
            f.level_mag++;
        }
        else
        {
            lives = clamp(lives + 1, 1, f.LIVES_MAX);
        }
        break;
    case 2:
        if (f.level_lif < 9)
        {
            f.level_lif++;
        }
        else
        {
            lives = clamp(lives + 1, 1, f.LIVES_MAX);
        }
        break;
}
update_LevelUp_1b(1, 1, 1);
if (g.level_up_idx == 1)
{
    g.StatRestore_timer_mp = cont_cnt_mp() << 4;
}
else if (g.level_up_idx == 2)
{
    g.StatRestore_timer_hp = cont_cnt_hp() << 4;
}
aud_play_sound(get_audio_theme_track("_LevelUp"), -1, 0, -1, "_LevelUp");
