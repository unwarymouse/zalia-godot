set_background_color(p.C_BLK1);
if (g.counter1 >= SHOW_INFO_CUE)
{
    draw_text_(INFO_X, INFO_Y, save_name);
    draw_text_(LIVES_X, INFO_Y, string(lives));
    draw_text_(TIMES_SYMBOL_X, INFO_Y, "*", -1, global.PI_GUI1);
}
if (g.counter1 >= SHOW_LINK_CUE)
{
    draw_pc_skin(LINK_X + 8, LINK_Y + 16, 1, 1, global.pc.behavior_IDLE, 0, -1, -1, global.PI_PC1);
}
