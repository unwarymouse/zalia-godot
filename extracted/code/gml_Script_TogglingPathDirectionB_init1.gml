init_vars_go_A();
init_vars_Challenge_1a();
var _a = 1;
SUB_STATE_1 = _a++;
SUB_STATE_2 = _a++;
SUB_STATE_3 = _a++;
SUB_STATE_4 = _a++;
sub_state = SUB_STATE_1;
DUR_DELAY_1 = 20;
DUR_SELF_CONTROL1_DELAY = 32 - DUR_DELAY_1;
DUR_SELF_CONTROL2_DELAY = 0;
DUR_PLYR_CONTROL1_DELAY = 8;
RADIUS = 64;
RADIUS = 56;
path_dir = 1;
LOC_TOP = 1;
LOC_RGT = 2;
LOC_BTM = 3;
LOC_LFT = 4;
location_a = LOC_TOP;
location_b = LOC_RGT;
loc_b_reached = 0;
SPEED1 = 16;
PI_FRWD = global.PI_MOB_RED;
PI_BKWD = global.PI_MOB_BLU;
if (path_dir)
{
    GO_init_palidx(PI_FRWD);
}
else
{
    GO_init_palidx(PI_BKWD);
}
ARROW_SPR_A1 = 697;
ARROW_SPR_A1 = 698;
ARROW_SPR_A2 = 696;
ARROW_CNT = ((RADIUS >> 3) - 2) << 2;
dg_arrows = ds_grid_create(ARROW_CNT, 3);
ds_grid_clear(dg_arrows, 0);
arrow_lit_idx = 0;
ARROW_SPR_B1 = 701;
ARROW_SPR_B2 = 699;
dg_a = ds_grid_create(4, 3);
ds_grid_clear(dg_a, 0);
