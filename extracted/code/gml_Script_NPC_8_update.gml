if (f.items & 256)
{
    NPC_update_3(x, y);
}
if (NPC_update_1())
{
    exit;
}
update_EF11();
NPC_update_2();
