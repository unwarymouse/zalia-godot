GO_depth_init(-248);
GO_set_sprite(id, 243);
DRAW_YOFF = 0;
VSPD_CHANGE = 2;
vspd_change = VSPD_CHANGE;
HSPD = 16;
VSPD_MAX = 48;
SPAWN_YOFF = 32;
switch (ver)
{
    case 1:
        HSPD = 16;
        VSPD_MAX = 48;
        SPAWN_YOFF = 32;
        break;
    case 2:
        HSPD = 24;
        VSPD_MAX = 46;
        SPAWN_YOFF = 36;
        break;
    case 3:
        HSPD = 24;
        VSPD_MAX = 56;
        SPAWN_YOFF = 48;
        break;
}
if (wINw(xl, ww, viewXL(), viewW()) && global.pc.state == global.pc.state_SPAWN && g.exit_enter.side & 3)
{
    hspd = 0;
    vspd = 0;
    if (g.exit_enter.side & 1)
    {
        set_xy(id, viewXL() - ww, y);
    }
    else
    {
        set_xy(id, viewXR() + ww, y);
    }
    GO_update_cam_vars();
    g.view_at_rm_edge = g.exit_enter.side & 3;
}
