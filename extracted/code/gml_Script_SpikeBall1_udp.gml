can_draw_self = 1;
switch (ver)
{
    case 1:
        GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
        break;
    case 2:
        GO_set_sprite(id, ds_list_find_value(dl_sprites, !(g.counter1 & 2)));
        var _SEQ_IDX = (g.counter1 >> 1) & 3;
        palidx = flash_pal_indices >> (_SEQ_IDX << 3);
        palidx &= 255;
        break;
}
