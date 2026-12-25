NPC_udp_2();
can_draw_self = 1;
yScale = 1;
palidx = palidx_def;
if (!is_undefined(sprite_datakey))
{
    switch (sprite_datakey)
    {
        default:
            NPC_udp_1(NPC_get_sub_sprite_idx());
            break;
        case "_Ache":
            GO_set_sprite(id, 76);
            if ((behavior << 1) & 255)
            {
                if (g.counter1 & 8)
                {
                    GO_set_sprite(id, 77);
                }
            }
            else
            {
                yScale = -1;
            }
            break;
        case "_Aneru":
            NPC_udp_1(!(g.counter1 & 8));
            break;
        case "_Bot":
            var _COUNTER = counter;
            if (!is_idle && g.counter1 & 24)
            {
                counter = 12;
            }
            else
            {
                counter = 0;
            }
            Bot_udp();
            counter = _COUNTER;
            break;
        case "_Girubokku":
            NPC_udp_Girubokku();
            break;
        case "_Octorok":
            NPC_udp_1(!(g.counter1 & 16));
            break;
        case "_Moa":
            yScale = sign_(g.counter1 & 16);
            break;
        case "_Moblin":
            NPC_udp_1(NPC_get_sub_sprite_idx());
            break;
    }
}
