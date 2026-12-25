init_vars_go_A();
init_vars_Challenge_1a();
var _a = 1;
SUB_STATE_1 = _a++;
SUB_STATE_2 = _a++;
SUB_STATE_3 = _a++;
sub_state = SUB_STATE_1;
path_dir = 1;
door_spr = g.Doorway1_SPR;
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
GO_init_palidx(global.PI_BGR2);
DOOR_SPR_W = sprite_get_width(door_spr);
DOOR_SPR_H = sprite_get_height(door_spr);
DOOR_BGR_W = DOOR_SPR_W;
DOOR_BGR_H = min(33, DOOR_SPR_H);
DOOR_BGR_H = DOOR_SPR_H;
ARROW_SPR1 = 692;
ARROW_SPR2 = 693;
if (path_dir)
{
    arrow_pi = PI_FRWD;
}
else
{
    arrow_pi = PI_BKWD;
}
dg_doors = ds_grid_create(0, 3);
DOOR_HB_W = DOOR_SPR_W - 6;
