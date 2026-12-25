Boss_init_2();
GO_depth_init(global.pc.depth + 1);
GO_init_palidx(global.PI_MOB_RED);
GROUND_Y = g.rm_h - 24;
GROUND_Y = get_ground_y(arena_x, GROUND_Y, 1, spawn_yt + hh);
behavior = 0;
behavior_at_udp = behavior;
sub_state = 0;
attack_phase = 0;
walk_frame = 0;
down_held = 0;
is_blocking_attack = 0;
HP_IDX = 6;
hp = ds_list_find_value(g.dl_HP_DEFAULT, HP_IDX);
to_pc_dir_x = -1;
to_pc_dir_y = -1;
facing_dir = to_pc_dir_x;
xScale = to_pc_dir_x;
x_scale_prev = xScale;
x_prev = x;
y_prev = y;
hspd_dir_next = to_pc_dir_x;
ogr = 0;
GRAV_ADD = 60;
TERMINAL_VELOCITY = 4;
uses_vspd_sub = 0;
timer1 = 0;
timer2 = 0;
timer3 = 0;
var _val;
if (f.quest_num == 1)
{
    _val = "_ShadowBoss01";
}
else
{
    _val = "_ShadowBoss02";
}
Boss_set_MusicBattle_props(_val);
BodyHB_color = 65535;
ShieldHB_IDX_LOW = 9;
ShieldHB_IDX_HGH = ShieldHB_IDX_LOW + 1;
ShieldHB_IDX = ShieldHB_IDX_HGH;
ShieldHB_idx = ShieldHB_IDX;
GOB_update_shield_offsets();
update_shield_hb();
SwordHB_collidable = 0;
SwordHB_W = 14 + g.HB_ADJ_W;
SwordHB_H = 2 + g.HB_ADJ_H;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
SwordHB_x_base = 0;
SwordHB_y_base = 0;
SwordHB_x = 0;
SwordHB_y = 0;
