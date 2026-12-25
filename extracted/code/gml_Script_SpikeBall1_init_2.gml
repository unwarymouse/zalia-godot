switch (ver)
{
    case 1:
        ds_list_set(dl_sprites, 1, 580);
        ds_list_set(dl_sprites, 0, 580);
        break;
    case 2:
        ds_list_set(dl_sprites, 1, 384);
        ds_list_set(dl_sprites, 0, 383);
        break;
}
GO_sprite_init(ds_list_find_value(dl_sprites, 0));
