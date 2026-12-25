with (g.PAUSE_MENU)
{
    if (dungeon_vis_rgt < argument0)
    {
        dungeon_vis_rgt = argument0;
    }
    if (dungeon_vis_lft > argument0)
    {
        dungeon_vis_lft = argument0;
    }
    if (dungeon_vis_btm < argument1)
    {
        dungeon_vis_btm = argument1;
    }
    if (dungeon_vis_top > argument1)
    {
        dungeon_vis_top = argument1;
    }
}
