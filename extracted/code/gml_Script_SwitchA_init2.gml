GO_depth_init(177);
SPR_HEAD = 639;
SPR_POLE = 640;
sprite = SPR_HEAD;
GO_set_sprite_index(SPR_HEAD);
facing_dir = 1;
var _a = 0;
SUB_ST_IDLE = _a++;
SUB_ST_MOVE = _a++;
SUB_ST_MOVI = _a++;
SUB_ST_MOVO = _a++;
SUB_ST_GOAL = _a++;
SUB_ST_COMP = _a++;
sub_state = SUB_ST_IDLE;
tmr_hold = 0;
timer = 0;
if (!is_undefined(dk_spawn) && val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Duration")) + 1)
{
    DUR_GOAL = ds_map_find_value(g.dm_spawn, dk_spawn + "_Duration");
}
else
{
    DUR_GOAL = 128;
}
if (!is_undefined(dk_spawn) && val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction")))
{
    orientation = ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction");
}
else
{
    orientation = 0;
}
orientation &= 3;
if (orientation & 2)
{
    yScale = -1;
}
else
{
    yScale = 1;
}
IMG_ANG = orientation * 90;
if (!is_undefined(dk_spawn) && val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Length")))
{
    POLE_UNITS = ds_map_find_value(g.dm_spawn, dk_spawn + "_Length");
}
else
{
    POLE_UNITS = 1;
}
MAX_LENGTH = POLE_UNITS << 3;
speed1 = 0;
SPD_I = 24;
SPD_O = 4;
var _BODY_W = 2;
var _BODY_L = 14;
var _BODY_COFF = 8 - (_BODY_W >> 1);
GOAL_X = x;
GOAL_Y = y;
GOAL_XX = GOAL_X - sprite_get_xoffset(sprite_index);
GOAL_YY = GOAL_Y - sprite_get_yoffset(sprite_index);
DIR_IN = 1;
switch (orientation)
{
    case 0:
        DIR_IN = -1;
        x += (MAX_LENGTH * -DIR_IN);
        BodyHB_w = _BODY_W;
        BodyHB_h = _BODY_L;
        BodyHB_xoff = -(BodyHB_w >> 1) + (_BODY_COFF * -DIR_IN);
        BodyHB_yoff = -(BodyHB_h >> 1);
        break;
    case 1:
        DIR_IN = 1;
        y += (MAX_LENGTH * -DIR_IN);
        BodyHB_w = _BODY_L;
        BodyHB_h = _BODY_W;
        BodyHB_xoff = -(BodyHB_w >> 1);
        BodyHB_yoff = -(BodyHB_h >> 1) + (_BODY_COFF * -DIR_IN);
        break;
    case 2:
        DIR_IN = 1;
        x += (MAX_LENGTH * -DIR_IN);
        BodyHB_w = _BODY_W;
        BodyHB_h = _BODY_L;
        BodyHB_xoff = -(BodyHB_w >> 1) + (_BODY_COFF * -DIR_IN);
        BodyHB_yoff = -(BodyHB_h >> 1);
        break;
    case 3:
        DIR_IN = -1;
        y += (MAX_LENGTH * -DIR_IN);
        BodyHB_w = _BODY_L;
        BodyHB_h = _BODY_W;
        BodyHB_xoff = -(BodyHB_w >> 1);
        BodyHB_yoff = -(BodyHB_h >> 1) + (_BODY_COFF * -DIR_IN);
        break;
}
xl = x - 8;
yt = y - 8;
update_draw_xy();
update_body_hb_3a();
