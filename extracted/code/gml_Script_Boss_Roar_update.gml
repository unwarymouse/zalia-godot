if (!g.mod_BossRoar)
{
    exit;
}
if (Roar_timer)
{
    Roar_timer--;
    if (!Roar_timer)
    {
        Roar_timer = Roar_DELAY;
        aud_play_sound(Audio.SND_BOSS_ROAR);
    }
}
