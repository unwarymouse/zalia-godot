if (!g.game_end_state)
{
    instance_destroy();
    exit;
}
g.cutscene = g.CUTSCENE_GAME_END_1A;
Cutscene_init();
scr_step = 1269;
scr_draw = 1270;
scr_inst_end = 1267;
depth = -15;
with (HUD)
{
    instance_destroy();
}
audio_stop_sound(Audio.mus_rm_inst);
Audio.mus_rm_intr = 0;
Audio.mus_rm_body = 0;
TRIFORCE_SPR = 479;
p.triforce_pi = global.PI_MOB_PUR;
dg_triforce = ds_grid_create(3, 3);
f.hp = get_stat_max("_Heart");
f.mp = get_stat_max("_Magic");
