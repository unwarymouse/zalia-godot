DRAW_YOFF = 0;
switch (1)
{
    case 1:
        SPR_A = 200;
        SPR_B = 198;
        SPR_C = 199;
        GO_set_sprite(id, SPR_A);
        break;
    case 2:
        break;
    case 3:
        break;
    case 4:
        break;
}
GO_init_palidx(global.PI_MOB_RED);
GO_init_palidx(global.PI_MOB_BLU);
GO_init_palidx(global.PI_MOB_PUR);
SPR_SPIKES_A = 586;
SPR_SPIKES_B = 587;
SPR_SPIKES_C = 588;
spikes_spr = SPR_SPIKES_A;
PUPIL_COLOR = get_pal_color(p.pal_rm_curr, palidx, "B");
pupil_xoff = 0;
pupil_yoff = 0;
Idle_DURATION1 = 64;
Idle_timer = Idle_DURATION1;
auto_return_state = 0;
SPEED1 = 32;
speed1 = SPEED1;
hspd = 0;
vspd = 0;
switch (ver)
{
    case 1:
        move_dirs = 3;
        break;
    case 2:
        move_dirs = 12;
        break;
    case 3:
        move_dirs = 15;
        break;
}
trig_canDraw = 0;
trig_color = 255;
var _REACH = 8;
trig_hori_W = ww;
trig_hori_H = hh + _REACH;
trig_hori_w = trig_hori_W;
trig_hori_h = trig_hori_H;
trig_hori_x = x - (trig_hori_w >> 1);
trig_hori_y = y - (trig_hori_h >> 1);
trig_vert_W = ww + _REACH;
trig_vert_H = hh;
trig_vert_w = trig_vert_W;
trig_vert_h = trig_vert_H;
trig_vert_x = x - (trig_vert_w >> 1);
trig_vert_y = y - (trig_vert_h >> 1);
update_trig_hb_1();
