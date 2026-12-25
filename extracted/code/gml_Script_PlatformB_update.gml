x_prev = x;
y_prev = y;
GO_update_cam_vars();
update_EF11();
if (hspd)
{
    updateX();
}
if (vspd)
{
    updateY();
}
switch (ver)
{
    case 1:
        if (hspd_dir)
        {
            if (x >= (ww_ + g.rm_w))
            {
                set_xy(id, -(x & 255), y);
            }
        }
        else if (x <= -ww_)
        {
            set_xy(id, (x & 255) + g.rm_w, y);
        }
        break;
    case 2:
        break;
}
Platform_update_1a();
GO_update_cam_vars();
update_EF11();
