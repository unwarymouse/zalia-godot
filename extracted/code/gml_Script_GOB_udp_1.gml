if (g.counter1 & argument0)
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 1));
}
else
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
