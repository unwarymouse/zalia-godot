can_draw_self = 1;
if (timer & 127)
{
    sprite = ds_list_find_value(dl_sprites, 0);
}
else
{
    sprite = ds_list_find_value(dl_sprites, 1);
}
