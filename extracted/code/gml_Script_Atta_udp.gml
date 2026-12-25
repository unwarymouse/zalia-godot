can_draw_self = 1;
if (counter >= (DUR_COOLDOWN - 4) && counter <= (DUR_COOLDOWN + 32))
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 1));
}
else
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
