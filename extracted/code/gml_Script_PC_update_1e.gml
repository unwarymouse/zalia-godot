g.last_pc_x = x;
g.last_pc_y = y;
g.last_dist_from_view_x = g.last_pc_x - view_xview[0];
g.last_dist_from_view_y = g.last_pc_y - view_yview[0];
g.last_pc_xscale = xScale;
if (!Input.Attack_held && StabFrenzy_charge_counter < 128)
{
    StabFrenzy_charge_counter = 0;
}
