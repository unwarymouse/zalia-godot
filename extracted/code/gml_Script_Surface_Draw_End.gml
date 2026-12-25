if (can_update_frame_)
{
    if (draw_clear_color != -1)
    {
        draw_clear(draw_clear_color);
        draw_clear_color = -1;
    }
    else
    {
        if (g.FallScene_timer > 2)
        {
            draw_falling_scene();
        }
        if (g.MaskWideView && g.MaskWideView_w > 0)
        {
            draw_sprite_(525, 0, viewXL(), viewYT(), -1, g.MaskWideView_w, viewH(), p.C_BLK1);
            draw_sprite_(525, 0, viewXR() - g.MaskWideView_w, viewYT(), -1, g.MaskWideView_w, viewH(), p.C_BLK1);
        }
        if (ScreenShake_surf_xl != 0 || ScreenShake_surf_yt != 0)
        {
            var _SURF = surface_create(application_surface_w, application_surface_h);
            surface_copy(_SURF, 0, 0, application_surface);
            if (global.application_surface_draw_enable_state)
            {
                draw_clear_alpha(c_black, 0);
                draw_surface(_SURF, ScreenShake_surf_xl, ScreenShake_surf_yt);
            }
            else
            {
                surface_set_target(_SURF);
                draw_clear_alpha(c_black, 0);
                draw_surface(application_surface, ScreenShake_surf_xl, ScreenShake_surf_yt);
                surface_reset_target();
                surface_copy(application_surface, 0, 0, _SURF);
            }
            surface_free(_SURF);
        }
    }
}
if (can_update_frame_)
{
    if (!surface_exists(srf_app_paused_frame))
    {
        srf_app_paused_frame = surface_create(application_surface_w, application_surface_h);
    }
    surface_copy(srf_app_paused_frame, 0, 0, application_surface);
}
else if (surface_exists(srf_app_paused_frame))
{
    surface_copy(application_surface, 0, 0, srf_app_paused_frame);
}
if (can_draw_keys)
{
    draw_key_stats();
}
if (can_draw_hints)
{
    draw_rando_hints();
}
if (g.dev_invState & 4088)
{
    dev_draw_invState();
}
if (global.RenderFrameDelay_state && global.RenderFrameDelay_timer)
{
    draw_RenderFrameDelay_state();
}
dev_draw_app_paused_icon();
dev_draw_app_frame_count();
if (AppVersion_can_draw)
{
    draw_sprite_(525, 0, AppVersion_xl, AppVersion_yt, -1, (string_length(AppVersion_TEXT) << 8) + (AppVersion_PAD << 1), 8 + (AppVersion_PAD << 1), 0);
    draw_text_(AppVersion_xl + AppVersion_PAD, AppVersion_yt + AppVersion_PAD, AppVersion_TEXT);
}
