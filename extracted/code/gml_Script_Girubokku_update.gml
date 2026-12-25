if (cs & 16)
{
    enemy_collide_pc_body();
}
if (!timer)
{
    if (counter & 32)
    {
        if (counter & 64)
        {
            vspd = 248;
        }
        else
        {
            vspd = 8;
        }
        updateY();
    }
    counter = (counter + 1) & 255;
    if (!(counter & 63))
    {
        facing_dir = dir_to_pc(id);
    }
    hspd = (8 * facing_dir) & 255;
    updateX();
    update_EF11();
    if (!GOB_shield_collision_1a() || f.items & 32768)
    {
        GOB_update_2();
        if (!(rand() & 31))
        {
            timer = 63;
        }
    }
}
else
{
    GOB_update_2();
}
