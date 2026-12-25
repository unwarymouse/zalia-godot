with (f)
{
    var _C1 = xpPending > 0;
    var _C2 = xpDrain > 0 && xp > 0;
    if (_C1)
    {
        var _AMT = 1;
        if (xpPending > 10)
        {
            _AMT = 10;
        }
        xpPending -= _AMT;
        xp += _AMT;
    }
    else if (_C2)
    {
        var _AMT = 1;
        if (xpDrain >= 10)
        {
            _AMT = 10;
        }
        xpDrain -= _AMT;
        xp -= _AMT;
    }
    else
    {
        xpDrain = 0;
    }
    if (_C1 || _C2)
    {
        xp = clamp(xp, 0, 9999);
        if (!audio_is_playing(get_audio_theme_track("_XPTick")))
        {
            aud_play_sound(get_audio_theme_track("_XPTick"));
        }
    }
    if (g.gui_state == g.gui_state_NONE && !g.cutscene && xp >= xpNext)
    {
        g.gui_state = g.gui_state_LEVEL_UP;
    }
}
