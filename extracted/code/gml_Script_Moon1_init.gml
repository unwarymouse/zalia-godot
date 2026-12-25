if (!global.Halloween1_enabled)
{
    instance_destroy();
    exit;
}
scr_update = 1347;
scr_draw = 1348;
GO_sprite_init(637);
GO_depth_init(g.DEPTH_STARS - 1);
GO_init_palidx(global.PI_MOB_ORG);
CAM_LOCKED = 1;
if (CAM_LOCKED)
{
    var _x = viewW();
    _x -= ww_;
    _x -= 96;
    X_OFF = _x;
    var _y = 0;
    _y += hh_;
    _y += 32;
    if (g.town_name == "_New_Kasuto")
    {
        _y += 48;
    }
    Y_OFF = _y;
    ADJUST_DIST = 1024;
    _x = viewXL() + X_OFF;
    _x += ((room_width - viewXR()) div ADJUST_DIST);
    _y = viewYT() + Y_OFF;
    _y += ((room_height - viewYB()) div ADJUST_DIST);
    set_xy(id, _x, _y);
}
else
{
    var _x = room_width;
    _x -= ww_;
    _x -= 128;
    X1 = _x;
    var _y = 0;
    _y += hh_;
    _y += 16;
    Y1 = _y;
    set_xy(id, X1, Y1);
}
can_draw_self = 1;
