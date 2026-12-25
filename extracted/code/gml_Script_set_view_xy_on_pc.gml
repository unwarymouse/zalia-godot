if (g.view_lock & 3)
{
    _x = viewXL();
}
else
{
    _x = global.pc.x - viewW_();
}
var _x = clamp(_x, cam_xl_min(), cam_xl_max());
if (g.view_lock & 12)
{
    _y = viewYT();
}
else
{
    _y = global.pc.y - viewH_();
}
var _y = clamp(_y, cam_yt_min(), cam_yt_max());
set_camera_xy(_x, _y);
