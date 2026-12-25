var _MAX_MP = get_stat_max("_Magic");
if (f.items & 16384 && !g.StatRestore_timer_mp && f.mp < _MAX_MP && !(g.counter0 & 127))
{
    if (!(g.counter0 & 255) || f.mp & 4)
    {
        adjust_stat(0, 2);
    }
}
if (!g.StatRestore_timer_hp && !g.StatRestore_timer_mp)
{
    exit;
}
if (!audio_is_playing(get_audio_theme_track("_CursorSpellMenu")))
{
    aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
}
var _TIMER = g.counter1;
if (g.mod_STAT_RESTORE_1)
{
    _TIMER = g.counter0;
}
if (_TIMER & 1 && g.StatRestore_timer_hp)
{
    var _MAX_HP = get_stat_max("_Heart");
    adjust_stat(2, 0);
    if (f.hp == _MAX_HP)
    {
        g.StatRestore_timer_hp = 0;
    }
    else
    {
        g.StatRestore_timer_hp--;
    }
}
if (!(_TIMER & 1) && g.StatRestore_timer_mp)
{
    adjust_stat(0, 2);
    if (f.mp == _MAX_MP)
    {
        g.StatRestore_timer_mp = 0;
    }
    else
    {
        g.StatRestore_timer_mp--;
    }
}
