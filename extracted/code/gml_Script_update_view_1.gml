var _pad = 0;
var _diff = 0;
var _dist0 = 0;
var _PC_DIR_BITS = 0;
if (global.pc.x_change != 0)
{
    _PC_DIR_BITS |= (1 << !global.pc.x_change_dir);
}
if (global.pc.y_change != 0)
{
    _PC_DIR_BITS |= (4 << !global.pc.y_change_dir);
}
view_at_rm_edge = 0;
if (!cam_xl_range())
{
    view_at_rm_edge |= 3;
}
if (!(view_at_rm_edge & 3) && !(view_lock & 3 & _PC_DIR_BITS))
{
    _diff = 0;
    _pad = 2;
    if ((cam_xr_max() - viewXR()) <= _pad)
    {
        if (global.pc.x_change_dir || global.pc.view_xl_dist > viewW_())
        {
            view_at_rm_edge |= 1;
        }
    }
    if ((viewXL() - cam_xl_min()) <= _pad)
    {
        if (!global.pc.x_change_dir || global.pc.view_xl_dist < viewW_())
        {
            view_at_rm_edge |= 2;
        }
    }
    if (use_smooth_cam_x || !(view_at_rm_edge & 3))
    {
        switch (global.ViewCatchUp_VER)
        {
            default:
                _diff = update_view_1a(global.pc.x_change, use_smooth_cam_x, global.pc.x, viewXC());
                break;
            case 1:
                if ((global.ViewCatchUp_state & 1 && global.pc.x > viewXC()) || (global.ViewCatchUp_state & 2 && global.pc.x < viewXC()))
                {
                    _dist0 = abs(global.pc.x - viewXC());
                    global.ViewCatchUp_move_x += (global.ViewCatchUp_SPEED_X * min(_dist0 / global.ViewCatchUp_DIST1, 1));
                    _diff = min(floor(global.ViewCatchUp_move_x), _dist0);
                    _diff *= sign_(global.pc.x > viewXC());
                    global.ViewCatchUp_move_x = frac(global.ViewCatchUp_move_x);
                }
                else
                {
                    _diff = update_view_1a(global.pc.x_change, use_smooth_cam_x, global.pc.x, viewXC());
                }
                break;
            case 2:
                if (global.ViewCatchUp_x_duration && global.ViewCatchUp_x_duration > global.ViewCatchUp_x_time)
                {
                    var _X = floor(ease_in_out(global.ViewCatchUp_x_start, global.ViewCatchUp_x_distance, global.ViewCatchUp_x_time, global.ViewCatchUp_x_duration));
                    _diff = _X - viewXC();
                    global.ViewCatchUp_x_time++;
                    if (global.ViewCatchUp_x_time >= global.ViewCatchUp_x_duration)
                    {
                        _diff = global.ViewCatchUp_x_end - viewXC();
                    }
                }
                else
                {
                    _diff = update_view_1a(global.pc.x_change, use_smooth_cam_x, global.pc.x, viewXC());
                }
                break;
        }
        if (_diff != 0)
        {
            var _viewXL = viewXL();
            var _XL = clamp(viewXL() + _diff, cam_xl_min(), cam_xl_max());
            set_camera_xy(_XL, viewYT());
            if (_viewXL != viewXL())
            {
                view_dir_x = sign(viewXL() - _viewXL);
            }
        }
        switch (global.ViewCatchUp_VER)
        {
            case 1:
                if (global.ViewCatchUp_state & 3)
                {
                    if (global.pc.x == viewXC() || (viewXL() - cam_xl_min()) <= _pad || (cam_xr_max() - viewXR()) <= _pad)
                    {
                        if ((viewXL() - cam_xl_min()) <= _pad)
                        {
                            view_at_rm_edge |= 2;
                        }
                        else if ((cam_xr_max() - viewXR()) <= _pad)
                        {
                            view_at_rm_edge |= 1;
                        }
                        if (global.ViewCatchUp_state & 1)
                        {
                            global.ViewCatchUp_state ^= 1;
                        }
                        if (global.ViewCatchUp_state & 2)
                        {
                            global.ViewCatchUp_state ^= 2;
                        }
                        global.ViewCatchUp_move_x = 0;
                        g.pc_lock = 0;
                    }
                }
                break;
            case 2:
                if (global.ViewCatchUp_x_duration)
                {
                    if (global.ViewCatchUp_x_duration <= global.ViewCatchUp_x_time || global.pc.x == viewXC() || (viewXL() - cam_xl_min()) <= _pad || (cam_xr_max() - viewXR()) <= _pad)
                    {
                        if ((viewXL() - cam_xl_min()) <= _pad)
                        {
                            view_at_rm_edge |= 2;
                        }
                        else if ((cam_xr_max() - viewXR()) <= _pad)
                        {
                            view_at_rm_edge |= 1;
                        }
                        global.ViewCatchUp_x_start = 0;
                        global.ViewCatchUp_x_end = 0;
                        global.ViewCatchUp_x_distance = 0;
                        global.ViewCatchUp_x_time = 0;
                        global.ViewCatchUp_x_duration = 0;
                        g.pc_lock = 0;
                    }
                }
                if (!global.ViewCatchUp_x_duration)
                {
                    if (global.ViewCatchUp_state & 1)
                    {
                        global.ViewCatchUp_state ^= 1;
                    }
                    if (global.ViewCatchUp_state & 2)
                    {
                        global.ViewCatchUp_state ^= 2;
                    }
                }
                break;
        }
    }
}
if (!cam_yt_range())
{
    view_at_rm_edge |= 12;
}
if (!(view_at_rm_edge & 12) && !(view_lock & 12 & _PC_DIR_BITS))
{
    _diff = 0;
    _pad = 0;
    if ((cam_yb_max() - viewYB()) <= _pad)
    {
        if (global.pc.y_change_dir || global.pc.view_yt_dist > viewH_())
        {
            view_at_rm_edge |= 4;
        }
    }
    if ((viewYT() - cam_yt_min()) <= _pad)
    {
        if (!global.pc.y_change_dir || global.pc.view_yt_dist < viewH_())
        {
            view_at_rm_edge |= 8;
        }
    }
    if (use_smooth_cam_y || !(view_at_rm_edge & 12))
    {
        switch (global.ViewCatchUp_VER)
        {
            default:
                _diff = update_view_1a(global.pc.y_change, use_smooth_cam_y, global.pc.y, viewYC());
                break;
            case 1:
                if ((global.ViewCatchUp_state & 4 && global.pc.y > viewYC()) || (global.ViewCatchUp_state & 8 && global.pc.y < viewYC()))
                {
                    _dist0 = abs(global.pc.y - viewYC());
                    global.ViewCatchUp_move_y += (global.ViewCatchUp_SPEED_Y * min(_dist0 / global.ViewCatchUp_DIST1, 1));
                    _diff = min(floor(global.ViewCatchUp_move_y), _dist0);
                    _diff *= sign_(global.pc.y > viewYC());
                    global.ViewCatchUp_move_y = frac(global.ViewCatchUp_move_y);
                }
                else
                {
                    _diff = update_view_1a(global.pc.y_change, use_smooth_cam_y, global.pc.y, viewYC());
                }
                break;
            case 2:
                if (global.ViewCatchUp_y_duration && global.ViewCatchUp_y_duration > global.ViewCatchUp_y_time)
                {
                    var _Y = floor(ease_in_out(global.ViewCatchUp_y_start, global.ViewCatchUp_y_distance, global.ViewCatchUp_y_time, global.ViewCatchUp_y_duration));
                    _diff = _Y - viewYC();
                    global.ViewCatchUp_y_time++;
                    if (global.ViewCatchUp_y_time >= global.ViewCatchUp_y_duration)
                    {
                        _diff = global.ViewCatchUp_y_end - viewYC();
                    }
                }
                else
                {
                    _diff = update_view_1a(global.pc.y_change, use_smooth_cam_y, global.pc.y, viewYC());
                }
                break;
        }
        if (_diff != 0)
        {
            var _viewYT = viewYT();
            var _YT = clamp(viewYT() + _diff, cam_yt_min(), cam_yt_max());
            set_camera_xy(viewXL(), _YT);
            if (_viewYT != viewYT())
            {
                view_dir_y = sign(viewYT() - _viewYT);
            }
        }
        switch (global.ViewCatchUp_VER)
        {
            case 1:
                if (global.ViewCatchUp_state & 12)
                {
                    if (global.pc.y == viewYC() || (viewYT() - cam_yt_min()) <= _pad || (cam_yb_max() - viewYB()) <= _pad)
                    {
                        if ((viewYT() - cam_yt_min()) <= _pad)
                        {
                            view_at_rm_edge |= 8;
                        }
                        else if ((cam_yb_max() - viewYB()) <= _pad)
                        {
                            view_at_rm_edge |= 4;
                        }
                        if (global.ViewCatchUp_state & 4)
                        {
                            global.ViewCatchUp_state ^= 4;
                        }
                        if (global.ViewCatchUp_state & 8)
                        {
                            global.ViewCatchUp_state ^= 8;
                        }
                        global.ViewCatchUp_move_y = 0;
                        g.pc_lock = 0;
                    }
                }
                break;
            case 2:
                if (global.ViewCatchUp_y_duration)
                {
                    if (global.ViewCatchUp_y_duration <= global.ViewCatchUp_y_time || global.pc.y == viewYC() || (viewYT() - cam_yt_min()) <= _pad || (cam_yb_max() - viewYB()) <= _pad)
                    {
                        if ((viewYT() - cam_yt_min()) <= _pad)
                        {
                            view_at_rm_edge |= 8;
                        }
                        else if ((cam_yb_max() - viewYB()) <= _pad)
                        {
                            view_at_rm_edge |= 4;
                        }
                        global.ViewCatchUp_y_start = 0;
                        global.ViewCatchUp_y_end = 0;
                        global.ViewCatchUp_y_distance = 0;
                        global.ViewCatchUp_y_time = 0;
                        global.ViewCatchUp_y_duration = 0;
                        g.pc_lock = 0;
                    }
                }
                if (!global.ViewCatchUp_y_duration)
                {
                    if (global.ViewCatchUp_state & 4)
                    {
                        global.ViewCatchUp_state ^= 4;
                    }
                    if (global.ViewCatchUp_state & 8)
                    {
                        global.ViewCatchUp_state ^= 8;
                    }
                }
                break;
        }
    }
}
update_view_og();
global.pc.x_change = 0;
global.pc.y_change = 0;
