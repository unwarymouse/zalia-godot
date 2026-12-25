if (stun_timer)
{
    GOB_update_2();
    exit;
}
if (cs & 8)
{
    vspd = 0;
    set_xy(id, x, y + 1);
}
if (cs & 3)
{
    facing_dir = -facing_dir;
    hspd = -hspd & 255;
}
updateX();
if (cs & 4)
{
    facing_dir = dir_to_pc(id);
    hspd = (8 * facing_dir) & 255;
    vspd = 251 + (rand() & 1);
}
updateY2(48, 48);
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
