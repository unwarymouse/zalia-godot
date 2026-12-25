if (abilities & 2)
{
    if (cs & 3)
    {
        facing_dir = -facing_dir;
        hspd = byte_negate(hspd);
    }
    updateX();
}
Enemy_update_3();
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
