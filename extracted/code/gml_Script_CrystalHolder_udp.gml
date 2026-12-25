if (!canDrawCrystal && counter)
{
    exit;
}
can_draw_self = 1;
update_draw_xy();
palidx = GO_update_pal_flash(g.counter1, 1);
