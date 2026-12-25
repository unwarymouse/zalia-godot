Boss_init_2();
GO_init_palidx(global.PI_MOB_RED);
var _a = 0;
attack_state_IDLE = _a++;
attack_state_DRAWBACK = _a++;
attack_state_SWING = _a++;
attack_state = attack_state_IDLE;
if (f.quest_num > 1)
{
    projectile_OBJ = 240;
    projectile_VER = 1;
    projectile = projectile_OBJ;
    projectile_ver = projectile_VER;
}
ds_list_set(dl_sprites, attack_state_IDLE, 306);
ds_list_set(dl_sprites, attack_state_DRAWBACK, 307);
ds_list_set(dl_sprites, attack_state_SWING, 308);
GO_set_sprite(id, ds_list_find_value(dl_sprites, attack_state));
dl_Arm_SPRITES = ds_list_create();
ds_list_set(dl_Arm_SPRITES, attack_state_IDLE, 0);
ds_list_set(dl_Arm_SPRITES, attack_state_DRAWBACK, 299);
ds_list_set(dl_Arm_SPRITES, attack_state_SWING, 300);
Arm_sprite = ds_list_find_value(dl_Arm_SPRITES, attack_state);
Arm_xoff = 0;
Legs_sprite = 301;
Head_sprite = 305;
Head_xoff = 0;
Head_xscale = 1;
Boss_init_2b(-1);
if (f.quest_num > 1)
{
    HP_IDX = 20;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX += 2;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
if (g.dungeon_num != 1)
{
    HP_IDX += 3;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX += 1;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
DISTANCE1 = 32;
DISTANCE2 = DISTANCE1 + 16;
DURATION1 = 15;
DURATION2 = 96;
DURATION3 = DURATION2 - 16;
ProjAttack_timer1 = 16;
BodyHB_color = 16711680;
SwordHB_XOFF = 16 + g.HB_ADJ_X;
SwordHB_YOFF = 16 + g.HB_ADJ_Y;
SwordHB_W = 14 + g.HB_ADJ_W;
SwordHB_H = 1 + g.HB_ADJ_H;
SwordHB_xoff = SwordHB_XOFF * facing_dir;
SwordHB_yoff = SwordHB_YOFF;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
ShieldHB_color = 16777215;
ShieldHB_IDX = 8;
ShieldHB_idx = ShieldHB_IDX;
