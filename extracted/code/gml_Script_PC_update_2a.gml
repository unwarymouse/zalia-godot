if (in_restore_house)
{
    exit;
}
GO_update_cam_vars();
if (g.mod_PCUpdate1)
{
    if (!inRange(iframes_timer, 1, 2) || !(g.counter1 & 1))
    {
        PC_udp();
    }
}
else
{
    PC_udp();
}
PC_update_SwordHB_xy();
