NPC_udp_2();
can_draw_self = 1;
GO_set_sprite(id, ds_list_find_value(g.dl_Fairy_SPRITES, !(g.counter1 & 4)));
xScale = 1;
draw_yoff = get_fairy_yoff(3);
