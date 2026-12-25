can_draw_self = 1;
if (BodyHB_idx == BODY_HB_IDX_TALL)
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
}
else
{
    GO_set_sprite(id, ds_list_find_value(dl_sprites, 1));
}
if (counter & 128)
{
    draw_yoff = counter ^ 255;
}
else
{
    draw_yoff = counter;
}
