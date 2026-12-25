Cutscene_init();
switch (object_index)
{
    case Cutscene_MoaiOpenMouth_1:
        GO_sprite_init(625);
        GO_depth_init(223);
        GO_init_palidx(global.PI_BGR4);
        break;
    case Cutscene_MoaiOpenMouth2:
        GO_sprite_init(627);
        GO_depth_init(223);
        GO_init_palidx(global.PI_BGR4);
        break;
}
var _a = 1;
SUB_STATE_IDLE = _a++;
SUB_STATE_ACTV1 = _a++;
SUB_STATE_OPEN1 = _a++;
SUB_STATE_OPEN2 = _a++;
SUB_STATE_DONE = _a++;
sub_state = SUB_STATE_IDLE;
DUR1 = 48;
DUR2 = 16;
DUR3 = 48;
ROWS = hh >> 3;
rows_up = 0;
