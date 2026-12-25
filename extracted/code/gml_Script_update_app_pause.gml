with (Input)
{
    g.app_adv_frame = g.app_paused && GP_Other4_pressed;
    if (GP_Other4_released || !GP_Other4_held)
    {
        g.adv_frame_held_counter = 0;
    }
    if (GP_Other4_held)
    {
        if (g.adv_frame_held_counter < 24)
        {
            g.adv_frame_held_counter++;
        }
        else
        {
            g.app_adv_frame = 1;
        }
        if (g.app_paused)
        {
            exit;
        }
    }
    if (g.app_paused && !GP_Other4_held)
    {
        if (GP_Other3_pressed || keyboard_check_pressed(vk_escape))
        {
            g.app_paused = 0;
        }
    }
    if (!g.app_paused && GP_Shoulder2L_held && GP_Shoulder2R_held && GP_Shoulder1R_held && GP_Shoulder1L_pressed)
    {
        g.app_paused = 1;
    }
}
