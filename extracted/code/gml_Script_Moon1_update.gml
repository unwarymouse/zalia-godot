if (CAM_LOCKED)
{
    var _x = viewXL() + X_OFF;
    _x += ((room_width - viewXR()) div ADJUST_DIST);
    var _y = viewYT() + Y_OFF;
    _y += ((room_height - viewYB()) div ADJUST_DIST);
    set_xy(id, _x, _y);
}
else
{
    var _x = X1;
    var _y = Y1;
    set_xy(id, _x, _y);
}
can_draw_self = 1;
