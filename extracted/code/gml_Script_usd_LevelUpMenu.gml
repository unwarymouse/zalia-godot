drawX = get_menu_x();
drawY = viewYT() + Y_BASE + 16;
cnt_draw_rows = g.menu_built_count << 1;
canDrawSections = g.menu_built_count;
if (g.menu_state == 7)
{
    canDrawStatIcon = !(g.gui_timer1 & 8);
}
else
{
    canDrawStatIcon = 1;
}
if (g.menu_state == 4)
{
    for (var i = 0; i <= 2; i++)
    {
        ds_list_set(dl_xp_next_stat, i, get_xp_next(i));
    }
}
