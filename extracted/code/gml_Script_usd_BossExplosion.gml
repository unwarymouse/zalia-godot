can_draw_self = 1;
xScale = 1;
if (timer & 8)
{
    sprite = ds_list_find_value(dl_sprites, 0);
}
else
{
    sprite = ds_list_find_value(dl_sprites, !is_undefined(ds_list_find_value(dl_sprites, 1)));
}
