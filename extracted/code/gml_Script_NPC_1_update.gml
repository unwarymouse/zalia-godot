if (NPC_update_1())
{
    exit;
}
update_EF11();
if (!(g.counter1 & 63))
{
    facing_dir = dir_to_pc(id);
}
counter = 0;
NPC_update_2();
