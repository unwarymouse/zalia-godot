if (is_ver(id, 145, 5))
{
    is_idle = sign(g.counter1 & 128);
}
else if (is_ver(id, 145, 1) || (is_ver(id, 145, 12) && val(ds_map_find_value(f.dm_quests, "_Talo_State")) == 1))
{
    NPC_update_3(global.pc.x, global.pc.y);
}
NPC_1_update();
