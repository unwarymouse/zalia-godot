x = view_xview[0];
y = view_yview[0];
Window_w = window_get_width();
Window_h = window_get_height();
application_surface_w = surface_get_width(application_surface);
application_surface_h = surface_get_height(application_surface);
can_update_frame_ = can_update_frame();
if (can_update_frame_ && g.FallScene_timer < 3)
{
    if (g.ChangeRoom_timer > 0 || is_exiting_rm() || is_exiting_ow())
    {
        draw_clear_color = global.BackgroundColor_scene;
    }
}
if (can_update_frame_ && g.MaskWideView)
{
    switch (g.MaskWideView)
    {
        case 1:
            with (TitleScreen)
            {
                if (!(counter & 3) && title_y > 0)
                {
                    g.MaskWideView = 2;
                    break;
                }
            }
            break;
        case 2:
            g.MaskWideView_w = max(g.MaskWideView_w - 0.25, 0);
            break;
    }
    if (g.MaskWideView_w <= 0)
    {
        g.MaskWideView = 0;
    }
}
ScreenShake_surf_xl = 0;
ScreenShake_surf_yt = 0;
if (can_update_frame_)
{
    if (g.ScreenShake_user_pref && g.ScreenShake_timer)
    {
        g.ScreenShake_timer--;
        if (g.ScreenShake_strength_x)
        {
            g.ScreenShake_xoff = (irandom(g.ScreenShake_strength_x - 1) + 1) * choose(1, -1);
        }
        if (g.ScreenShake_strength_y)
        {
            g.ScreenShake_yoff = (irandom(g.ScreenShake_strength_y - 1) + 1) * choose(1, -1);
        }
        if (g.ScreenShake_xoff != 0 || g.ScreenShake_yoff != 0)
        {
            if (global.application_surface_draw_enable_state)
            {
                ScreenShake_surf_xl = g.ScreenShake_xoff + viewXL();
                ScreenShake_surf_yt = g.ScreenShake_yoff + viewYT();
            }
            else
            {
                ScreenShake_surf_xl = g.ScreenShake_xoff * (application_surface_w div 480);
                ScreenShake_surf_yt = g.ScreenShake_yoff * (application_surface_h div 270);
            }
        }
    }
    else
    {
        g.ScreenShake_timer = 0;
        g.ScreenShake_xoff = 0;
        g.ScreenShake_yoff = 0;
        g.ScreenShake_strength_x = 0;
        g.ScreenShake_strength_y = 0;
    }
}
can_draw_keys = 0;
can_draw_hints = 0;
if (g.room_type == "A" && g.gui_state == g.gui_state_PAUSE && (g.PAUSE_MENU.state & 3) != g.PAUSE_MENU.state_MAP)
{
    var _KEYS_REQUESTED = keyboard_check(vk_f4) || Input.GP_Other2_held;
    var _HINT_REQUESTED = keyboard_check(vk_f3) || Input.GP_Other1_held;
    if (_KEYS_REQUESTED && !_HINT_REQUESTED && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations")))
    {
        can_draw_keys = 1;
    }
    if (_HINT_REQUESTED && !_KEYS_REQUESTED && global.RandoHints_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
    {
        can_draw_hints = 1;
    }
}
if (global.RenderFrameDelay_timer)
{
    global.RenderFrameDelay_timer--;
}
AppVersion_can_draw = keyboard_check(vk_f8);
if (AppVersion_can_draw)
{
    AppVersion_xl = viewXL() + 8;
    AppVersion_yt = viewYT() + 8;
}
RetroShaders_can_draw = 0;
if (RetroShaders_CAN_USE)
{
    if (global.RetroShaders_enabled)
    {
        RetroShaders_can_draw = (shd_SaturationBrightness_IS_COMPILED && (ds_grid_get(GEE.dg_Saturation, GEE.Saturation_ENABLE, 5) || ds_grid_get(GEE.dg_Brightness, GEE.Brightness_ENABLE, 5))) || (shd_ScanLines01_IS_COMPILED && ds_grid_get(GEE.dg_Scanlines, GEE.Scanlines_ENABLE, 5)) || (shd_Bloom01_IS_COMPILED && ds_grid_get(GEE.dg_Bloom, GEE.Bloom_ENABLE, 5)) || (shd_Blur01_IS_COMPILED && ds_grid_get(GEE.dg_Blur, GEE.Blur_ENABLE, 5));
    }
    if (RetroShaders_can_draw)
    {
        RetroShaders_u_dist_x = 1 / application_surface_w;
        RetroShaders_u_dist_y = 1 / application_surface_h;
        RetroShaders_u_pixel_scale_x = Window_w / application_surface_w;
        RetroShaders_u_pixel_scale_y = Window_h / application_surface_h;
        RetroShaders_SaturationBrightness_can_draw = shd_SaturationBrightness_IS_COMPILED && (ds_grid_get(GEE.dg_Saturation, GEE.Saturation_ENABLE, 5) || ds_grid_get(GEE.dg_Brightness, GEE.Brightness_ENABLE, 5));
        RetroShaders_Saturation_amount = ds_grid_get(GEE.dg_Saturation, GEE.Saturation_EDIT, 5) * (ds_grid_get(GEE.dg_Saturation, GEE.Saturation_ENABLE, 5) > 0);
        RetroShaders_Brightness_amount = ds_grid_get(GEE.dg_Brightness, GEE.Brightness_EDIT, 5) * (ds_grid_get(GEE.dg_Brightness, GEE.Brightness_ENABLE, 5) > 0);
        RetroShaders_Scanlines_can_draw = shd_ScanLines01_IS_COMPILED && ds_grid_get(GEE.dg_Scanlines, GEE.Scanlines_ENABLE, 5);
        RetroShaders_Scanlines_line_height = max(1, global.RetroShaders_surface_scale / 2);
        RetroShaders_Bloom_can_draw = shd_Bloom01_IS_COMPILED && ds_grid_get(GEE.dg_Bloom, GEE.Bloom_ENABLE, 5);
        RetroShaders_Blur_can_draw = ds_grid_get(GEE.dg_Blur, GEE.Blur_ENABLE, 5);
    }
}
color_tiles();
dev_tile_highlighting();
