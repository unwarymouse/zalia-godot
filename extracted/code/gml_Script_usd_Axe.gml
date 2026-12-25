can_draw_self = 1;
sprite = ds_list_find_value(dl_sprites, g.counter1 & 4 && !is_undefined(ds_list_find_value(dl_sprites, 1)));
if (g.counter1 & 8)
{
    xScale = 1;
    yScale = 1;
}
else
{
    xScale = -1;
    yScale = -1;
}
xScale *= facing_dir;
