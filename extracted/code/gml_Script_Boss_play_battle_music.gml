if (MusicBattle_INTRO || MusicBattle_BODY)
{
    if (MusicBattle_INTRO && MusicBattle_INTRO != MusicBattle_BODY)
    {
        aud_play_sound(MusicBattle_INTRO, Audio.PRIORITY_TOP, 0, -1, MusicBattle_THEME);
    }
    else if (MusicBattle_BODY)
    {
        aud_play_sound(MusicBattle_BODY, Audio.PRIORITY_TOP, 1, -1, MusicBattle_THEME);
    }
    Audio.can_play_boss_music = 1;
}
