if (g.MaskWideView_RESPAWN)
{
    g.MaskWideView = 1;
    g.MaskWideView_w = g.MaskWideView_W;
}
set_go_can_draw_self(0);
g.counter1 = 0;
g.pc_lock = 0;
g.cutscene = 0;
g.game_end_state = 0;
f.reen = "_WestA_0000";
ds_map_clear(g.dm_room_history);
audio_group_stop_all(1);
room_goto_(2);
