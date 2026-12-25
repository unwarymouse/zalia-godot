if (Idle_timer)
{
    Idle_timer--;
}
if (!Idle_timer)
{
    if (hspd)
    {
        updateX();
    }
    if (vspd)
    {
        updateY();
    }
}
GO_update_cs();
if (cs & 15)
{
    if (cs & 1 && x & 7)
    {
        set_xy(id, (x >> 3) << 3, y);
    }
    if (cs & 2 && x & 7)
    {
        set_xy(id, ((x >> 3) << 3) + 8, y);
    }
    if (cs & 8 && y & 7)
    {
        set_xy(id, x, ((y >> 3) << 3) + 8);
    }
    if (cs & 4 && y & 7)
    {
        set_xy(id, x, (y >> 3) << 3);
    }
    GO_update_cs();
    if (hspd)
    {
        hspd = byte_negate(hspd);
    }
    if (vspd)
    {
        vspd = byte_negate(vspd);
    }
    Idle_timer = Idle_DURATION1;
}
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
SpikeTrap_out_of_bounds(id);
