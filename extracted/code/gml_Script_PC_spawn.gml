var _side = g.exit_enter.side;
var _exit_type = g.exit_enter.exit_type;
var _ON_ELEVATOR = is_exit_type(_exit_type, g.EXIT_TYPE_ELEVATOR);
if (_ON_ELEVATOR)
{
    g.EnterRoom_control_timer = g.EnterRoom_DURATION_ELEV;
}
else if (_side & 3)
{
    g.EnterRoom_control_timer = g.EnterRoom_DURATION_SIDE;
}
else if (_side & 12)
{
    g.EnterRoom_control_timer = 0;
}
else
{
    g.EnterRoom_control_timer = g.EnterRoom_DURATION_DOOR;
}
set_pc_spawn_xy();
if (_side & 8 && !_ON_ELEVATOR)
{
    updateCSPoints();
    if (collide_solid_grid(csBtm1X, csBtm1Y) || collide_solid_grid(csBtm2X, csBtm2Y))
    {
        var _ROW = min(find_row_solid(0, csBtm1X >> 3, csBtm1Y >> 3, -1), find_row_solid(0, csBtm2X >> 3, csBtm2Y >> 3, -1));
        spawn_yt = (_ROW + 1) << 3;
        spawn_yt -= hh;
    }
}
depth = depth_def;
set_xlyt(id, spawn_xl, spawn_yt);
if ((_side & 3) == 1)
{
    xScale = -1;
}
else if ((_side & 3) == 2)
{
    xScale = 1;
}
else if (_ON_ELEVATOR)
{
    xScale = g.last_pc_xscale;
}
else
{
    xScale = sign_(x - (g.exit_enter.xl + (g.exit_enter.ww >> 1)));
}
var _clm = clamp(x >> 3, ((cam_xl_min() + ww_) >> 3) + 1, ((cam_xr_max() - ww_) >> 3) - 1);
var _row = clamp(yb >> 3, ((cam_yt_min() + hh) >> 3) + 2, (cam_yb_max() >> 3) - 2);
RescueDropOff_rc = (_row << 8) | _clm;
RescueDropOff_elevator = -4;
RescueDropOff_solid_inst = -4;
RmEnter_elevator = -4;
if (_ON_ELEVATOR)
{
    with (Elevator)
    {
        if (collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
        {
            with (global.pc)
            {
                RmEnter_elevator = other.id;
                RescueDropOff_elevator = other.id;
            }
            break;
        }
    }
}
Input.cPres = 0;
Input.hHeld = 0;
Input.dHeld = 0;
Input.held_0 = Input.held;
PC_set_behavior(behavior_IDLE);
attack_phase = 0;
Cucco_crouching_state = 0;
hspd = 0;
hspd_dir = xScale;
hspd_dir_spawn = hspd_dir;
vspd = 0;
vspd_dir = 1;
vspd_dir_spawn = vspd_dir;
draw_xoff = 0;
draw_yoff = 0;
update_draw_xy();
ocs = 0;
GO_update_cam_vars();
setCSOffsets();
PC_update_hitboxes_1a();
state = state_NORMAL;
sdm(" PC_spawn()  spawn_xl $" + hex_str(spawn_xl) + ", spawn_yt $" + hex_str(spawn_yt));
