can_draw_self = 1;
if (inRange(counter & 7, 3, 5))
{
    Legs_sprite = 302;
}
else
{
    Legs_sprite = 301;
}
Head_sprite = ds_list_find_value(dl_Head_SPRITES, Head_num - 1);
if (!pending_death)
{
    Head_xscale = dir_to_pc(id);
}
if (Head_sprite == 313)
{
    Head_xoff = -Head_xscale;
}
else
{
    Head_xoff = 0;
}
Head_yoff = -19 + min(Head_spawn_timer, 16);
