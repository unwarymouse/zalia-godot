NPC_udp_2();
can_draw_self = 1;
palidx = palidx_def;
if (!is_undefined(sprite_datakey))
{
    switch (sprite_datakey)
    {
        default:
            var _SUB = NPC_get_sub_sprite_idx();
            if (!_SUB && !is_talking)
            {
                _SUB = counter && counter < 32;
            }
            NPC_udp_1(_SUB);
            break;
        case "_Girubokku":
            NPC_udp_Girubokku();
            break;
    }
}
