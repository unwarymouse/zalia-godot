if (cs & 16)
{
    enemy_collide_pc_body();
}
GOB_update_2();
set_xy(id, x, y + get_hover_y_adj(3));
