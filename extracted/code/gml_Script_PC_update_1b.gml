if (control & control_SOUND1 && hspd && (g.counter1 & 7) == 1)
{
    Audio.walk_water_played_count++;
    if (Audio.walk_water_played_count & 1)
    {
        aud_play_sound(get_audio_theme_track("_WalkWater02"));
    }
    else
    {
        aud_play_sound(get_audio_theme_track("_WalkWater01"));
    }
}
var _timing = 0;
if (control & control_MOVE1)
{
    _timing = 1;
}
else if (control & control_MOVE2)
{
    _timing = 3;
}
if (!(g.counter1 & _timing))
{
    updateX();
}
