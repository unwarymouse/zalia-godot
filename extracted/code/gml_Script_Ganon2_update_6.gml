if (Ganon2_update_4())
{
    off_ground_reason = 0;
    set_xy(id, x, GROUND_Y - Slime_H_);
    vspd = 0;
    if (Ganon2_update_6a(argument0, argument1))
    {
        Ganon_update_xy();
        aud_play_sound(Jump_SOUND1);
    }
    return 0;
}
else
{
    Ganon_update_xy();
    if (Ganon2_update_4())
    {
        return 1;
    }
}
return 0;
