can_draw_self = 1;
if ((vspd - 2) & 255 & 128)
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 1));
}
else
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
