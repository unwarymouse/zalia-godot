Cutscene_init();
Cutscene_ShadowBoss_init();
scr_step = 1265;
scr_draw = 1266;
triforce_can_draw = 0;
TRIFORCE_SPR = 479;
p.triforce_pi = p.TRIFORCE_PI;
BOSS_SPAWN_DK = undefined;
with (BOSS_OBJ)
{
    other.BOSS_SPAWN_DK = dk_spawn;
}
ARENA_X = 0;
Boss_can_draw = 0;
Boss_SPR = 0;
Boss_PI = global.PI_GUI4;
Boss_pi = Boss_PI;
Boss_x = 0;
Boss_y = 0;
Boss_Raise_DIST = 32;
Boss_Target_y = 0;
Boss_vspd = 0;
if (f.quest_num >= 2)
{
    Blood_can_draw = 0;
    Blood_COLOR = p.C_RED3;
    Blood_x = 0;
    Blood_yt = 0;
    Blood_yb = 0;
    Blood_yb_MAX = 0;
    Blood_h = 2;
    Bottle_can_draw = 0;
    Bottle_SPR1 = 513;
    Bottle_SPR2 = 512;
    Bottle_spr = Bottle_SPR1;
    BottleTop_SPRITE = 510;
    Bottle_x = 0;
    Bottle_y = 0;
    BottleLiquid_level = 0;
    BottleLiquid_SPR = 515;
}
var _a = 0;
sub_state_BATTLE1 = _a++;
sub_state_POST_BATTLE1 = _a++;
sub_state_WALK_PC = _a++;
sub_state_REVEAL_TK = _a++;
sub_state_REVEAL_TK_A = _a++;
sub_state_REVEAL_TK_B = _a++;
sub_state_HOLD_TRIFORCE = _a++;
sub_state_REVEAL_SB = _a++;
sub_state_FILL_BOTTLE1 = _a++;
sub_state_FILL_BOTTLE2 = _a++;
sub_state_FILL_BOTTLE3 = _a++;
sub_state_FILL_BOTTLE4 = _a++;
sub_state_FILL_BOTTLE5 = _a++;
sub_state_FILL_BOTTLE6 = _a++;
sub_state_FILL_BOTTLE7 = _a++;
sub_state_HOLD_BOTTLE = _a++;
sub_state_DONE = _a++;
sub_state = sub_state_BATTLE1;
