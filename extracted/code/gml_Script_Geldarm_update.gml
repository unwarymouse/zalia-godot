canDrawScrunchHB = 0;
if (scrunch_dir != 0)
{
    if (scrunch_dir || !timer)
    {
        if (SEGMENTS > 5 && g.counter1 & 1)
        {
            set_xy(id, x, y + sign(scrunch_dir));
        }
        set_xy(id, x, y + scrunch_dir);
        if (yt >= MAX_Y)
        {
            set_xlyt(id, xl, MAX_Y);
            scrunch_dir = DIFF_UP;
            timer = 128;
        }
        else
        {
            if (yt <= MIN_Y)
            {
                set_xlyt(id, xl, MIN_Y);
                scrunch_dir = 0;
            }
            timer = 5;
        }
    }
    update_EF11();
    GOB_update_2a();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    exit;
}
if (ocsH1(id))
{
    canDrawScrunchHB = 1;
    Geldarm_update_scrunchHB();
    if (collide_pc_sword(scrunchX1, scrunchY1, SCRUNCH_W, scrunch_h))
    {
        scrunch_dir = DIFF_DW;
        timer = 1;
        aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
    }
    else if (collide_pc_body(scrunchX1, scrunchY1, SCRUNCH_W, scrunch_h))
    {
        enemy_collide_pc_body();
    }
    update_EF11();
    GOB_update_2a();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    exit;
}
