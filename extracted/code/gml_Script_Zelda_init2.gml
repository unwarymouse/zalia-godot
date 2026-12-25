can_draw_self_exception = 1;
if (g.rm_name != val(ds_map_find_value(g.dm_rm, "GameEnd1B_RM_NAME")))
{
    if ((ver == 1 && f.quest_num >= 2) || (ver == 2 && f.quest_num == 1))
    {
        state = 0;
        instance_destroy();
        exit;
    }
}
SPR_SLEP = 406;
SPR_WAKE = 407;
SPR_TALK = 408;
SPR_POSE1 = 410;
GO_set_sprite(id, SPR_SLEP);
GO_init_palidx(global.PI_BGR3);
DRAW_YOFF = 0;
xScale = 1;
var _a = 1;
SUB_STATE_IDLE = _a++;
SUB_STATE_SLEP = _a++;
SUB_STATE_WAKE = _a++;
SUB_STATE_TALK1 = _a++;
SUB_STATE_TALK2 = _a++;
SUB_STATE_KISS = _a++;
sub_state = SUB_STATE_SLEP;
dialogue_datakey = "0Z_00_";
dialogue_ver = "A";
NPC_catch_item();
if (f.quest_num == 1 && global.RandoHints_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Zelda_Hint")))
{
    with (GameObject_create(x - 8, y - 4, 136, 1))
    {
        dialogue_datakey = "_Zelda_Hint";
    }
}
if (ver == 2)
{
    sub_state = SUB_STATE_IDLE;
    GO_sprite_init(533);
    GO_set_sprite(id, SPR_POSE1);
    var _DIST = 24;
    set_xy(id, g.rm_w_ + _DIST, y);
    set_xy(global.pc, g.rm_w_ - _DIST, y);
    global.pc.spawn_xl = global.pc.xl;
    global.pc.spawn_yt = global.pc.yt;
    dialogue_datakey = "0Z_01_";
    dialogue_ver = "01";
    if (!val(ds_map_find_value(f.dm_quests, "_Zelda_Dialogue_State_Quest02")))
    {
        dialogue_ver = "02";
        NPC_activate_dialogue();
    }
}
