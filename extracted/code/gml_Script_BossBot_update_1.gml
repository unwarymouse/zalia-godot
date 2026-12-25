updateY();
GO_update_cs();
GOB_update_2();
if (cs & 4 && !(rand() & 7))
{
    facing_dir = dir_to_pc(id);
    hspd = (16 * facing_dir) & 255;
    vspd = 232;
    updateY();
    GO_update_cs();
    GOB_update_2();
}
if (!(cs & 4) && !(cs & 3))
{
    updateX();
}
if (cs & 16)
{
    enemy_collide_pc_body();
}
