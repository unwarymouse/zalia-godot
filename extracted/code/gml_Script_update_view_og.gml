with (g)
{
    view_xl_og = clamp(global.pc.x - 128, cam_xl_min(), cam_xr_max() - 256);
    view_xr_og = view_xl_og + 255;
    view_xc_og = view_xl_og + 128;
    view_yt_og = clamp(global.pc.y - 120, cam_yb_min() - 240, cam_yb_max() - 240);
    view_yb_og = view_yt_og + 239;
    view_yc_og = view_yt_og + 120;
}
