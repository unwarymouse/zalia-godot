if (!Ganon1_cs4())
{
    if (vspd < 128)
    {
        vspd = min(vspd, TERMINAL_VELOCITY);
    }
    updateY();
    GO_update_cs();
    if (!off_ground_reason)
    {
        off_ground_reason = 2;
    }
    if (off_ground_reason == 1 && vspd < 128)
    {
        Ganon1_update_battle_2();
    }
}
else if (vspd & 128)
{
    updateY();
    GO_update_cs();
}
else
{
    set_xy(id, x, Ground_y - hh_);
    if (off_ground_reason)
    {
        off_ground_reason = 0;
        return 1;
    }
}
return 0;
