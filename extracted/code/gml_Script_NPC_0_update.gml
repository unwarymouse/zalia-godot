can_draw_self = 1;
NPC_udp_2();
if (is_talking)
{
    if (g.dialogue_source == id)
    {
        exit;
    }
    is_talking = 0;
    if (object_index == NPC_0 && ver == 3)
    {
        state = 0;
    }
}
NPC_update_2();
