if (deathScreenEndTimer)
{
    deathScreenEndTimer--;
    if (!deathScreenEndTimer)
    {
        f.death_count++;
        lives--;
        if (lives > 0)
        {
            room_goto_(5);
        }
        else
        {
            room_goto_(6);
        }
    }
}
if (deathFlashTimer && g.timer_b == g.timer_b_DURATION1)
{
    deathFlashTimer--;
    if (!deathFlashTimer)
    {
        deathScreenEndTimer = DEATH_SCREEN_END_DUR;
    }
}
if (counter == DEATH_FLASH_TIMER_START_CUE)
{
    deathFlashTimer = DEATH_FLASH_TIMER_DUR;
}
counter++;
