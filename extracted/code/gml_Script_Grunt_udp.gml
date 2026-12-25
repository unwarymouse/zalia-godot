can_draw_self = 1;
behavior = ((g.counter1 & 16) >> 4) + 3;
if (behavior == 4)
{
    sprite = ds_list_find_value(dl_sprites, 1);
}
else
{
    sprite = ds_list_find_value(dl_sprites, 0);
}
if (g.counter1 & 8)
{
    Legs_sprite = 181;
}
else
{
    Legs_sprite = 180;
}
if (behavior == 4)
{
    spear_xoff1 = 20;
    spear_xoff2 = 12;
}
else
{
    spear_xoff1 = 8;
    spear_xoff2 = -12;
}
spear_xoff1 *= facing_dir;
spear_xoff2 *= facing_dir;
