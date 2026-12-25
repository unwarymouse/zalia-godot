GameObjectB_init();
var _a = 1;
sub_state_IDLE1 = _a++;
sub_state_IDLE2 = _a++;
sub_state_ATTACK0 = _a++;
sub_state_ATTACK = _a++;
sub_state = sub_state_IDLE1;
Top_SPR1 = 268;
Top_SPR2 = 269;
Top_spr = Top_SPR1;
Btm_SPR1 = 270;
Btm_SPR2 = 271;
Btm_spr = Btm_SPR1;
Idle_HSPD = 8;
Idle_Still_DUR = 128;
Idle_Still_DUR2 = Idle_Still_DUR - (Idle_Still_DUR >> 2);
Idle_Move_DUR = 192;
Attack_DIST = 96;
Attack_HSPD = Idle_HSPD + 4;
Attack_Delay_DUR = 8;
switch (sub_state)
{
    case sub_state_IDLE1:
        timer = Idle_Still_DUR;
        break;
    case sub_state_IDLE2:
        timer = Idle_Move_DUR;
        break;
}
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
SwordHB_W = 13;
SwordHB_H = 2;
SwordHB_XOFF = SwordHB_W + 1;
SwordHB_YOFF = 9;
SwordHB_xoff = SwordHB_XOFF * facing_dir;
SwordHB_yoff = SwordHB_YOFF;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
