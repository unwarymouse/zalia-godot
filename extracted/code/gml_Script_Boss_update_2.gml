update_EF11();
GOB_update_1(1);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (GOB_shield_collision_1a())
{
    exit;
}
GO_update_cs();
GOB_update_2();
if (cs & 16)
{
    enemy_collide_pc_body();
}
Boss_update_5();
