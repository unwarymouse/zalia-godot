Boss_init_2();
add_to_solid_inst_list(id);
GO_sprite_init(SPRITE1);
GO_init_palidx(PALIDX2);
DRAW_YOFF = 0;
facing_dir = 1;
xScale = facing_dir;
GROUND_Y = get_ground_y(g.rm_w_, (g.rm_row0 << 3) + 128, 1, (g.rm_row0 + 27) << 3);
set_xy(id, g.rm_w + 8 + ww_, GROUND_Y - hh_);
var _ROW = find_row_solid(0, 32, g.rm_row0, 1, -1, g.rm_row0 + 5) + 1;
var _CLM = find_clm_solid(0, 0, _ROW, 1, -1, 5);
LEFT_WALL_XR = _CLM << 3;
hp = HP;
timer = 4;
Crystal_x = x + Crystal_xoff;
Crystal_y = y + Crystal_yoff;
Crystal_YOFF1 = -5;
Crystal_Y1 = (GROUND_Y - Slime_H_) + Crystal_YOFF1;
EnergyBall_PI = global.PI_MOB_PUR;
var _PAL = build_pal(p.C_WHT1, p.C_ORG2, p.C_ORG1, p.C_BLK1, -2, -2, -2, -2);
var _LEN = string_length(_PAL);
var _POS = get_pal_pos(EnergyBall_PI + 1) - _LEN;
change_pal(strReplaceAt(p.pal_rm_new, _POS, _LEN, _PAL));
g.pc_lock = PC_LOCK;
global.pc.xScale = 1;
audio_group_stop_all(1);
Audio.can_play_mus_rm_body = 0;
Audio.can_play_boss_music = 0;
arena_xl = -32;
arena_xr = g.rm_w + (abs(arena_xl) << 1);
arena_w = arena_xr - arena_xl;
arena_x = arena_xl + (arena_w >> 1);
if (is_undefined(dk_spawn))
{
    dk_spawn = get_spawn_datakey(g.rm_name, "_PRIO", 0);
}
Defeated_DATAKEY = get_defeated_dk() + dk_spawn;
Fought_DATAKEY = dk_spawn + "_Battle" + "_Count" + "_Quest" + hex_str(f.quest_num);
if (val(ds_map_find_value(f.dm_quests, Defeated_DATAKEY)))
{
    set_xy(id, -(ww << 1), g.rm_h + hh);
    timer = 0;
    sub_state = sub_state_DONE;
}
else
{
    if (val(ds_map_find_value(f.dm_quests, Fought_DATAKEY)))
    {
        set_xy(id, StartBattle_X, y);
        DURATION9 = min(16, DURATION9 >> 3);
        timer = 4;
        sub_state = sub_state_RM_ENTER;
    }
    ds_map_set(f.dm_quests, Fought_DATAKEY, val(ds_map_find_value(f.dm_quests, Fought_DATAKEY)) + 1);
    ds_map_set(f.dm_quests, object_get_name(Ganon3) + "_Phase" + "02", 0);
}
