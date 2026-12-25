if (!Ganon1_cs4())
{
    if (!off_ground_reason)
    {
        off_ground_reason = 2;
    }
    vspd_grav = 2;
    if (vspd < 128)
    {
        vspd = min(vspd, TERMINAL_VELOCITY);
    }
    updateY();
    GO_update_cs();
    return 0;
}
else
{
    off_ground_reason = 0;
    set_xy(id, x, Ground_y - hh_);
    GO_update_cs();
    return 1;
}
return 1;
