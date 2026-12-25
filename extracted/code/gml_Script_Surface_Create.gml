var _START_TIME = current_time;
show_debug_message("");
show_debug_message("Surface_Create() START");
depth = -280;
x = 0;
y = 0;
timer = 0;
can_update_frame_ = 0;
ScreenShake_surf_xl = 0;
ScreenShake_surf_yt = 0;
application_surface_w = surface_get_width(application_surface);
application_surface_h = surface_get_height(application_surface);
srf_app_paused_frame = 0;
can_draw_hints = 0;
can_draw_keys = 0;
AppVersion_can_draw = 0;
AppVersion_TEXT = "V-1.7.12.0";
AppVersion_xl = 0;
AppVersion_yt = 0;
AppVersion_PAD = 1;
Window_w = window_get_width();
Window_h = window_get_height();
draw_clear_color = p.C_BLK1;
g.surf = id;
RoomPreview_VER = 0;
if (RoomPreview_VER)
{
    RoomPreview_surf = 0;
    RoomPreview_XL = 0;
    RoomPreview_YT = 0;
    RoomPreview_w = 256;
    RoomPreview_h = 256;
    RoomPreview_rm_name = "_WestA_00";
    RoomPreview_KEY1 = 113;
    RoomPreview_KEY2 = 114;
}
RetroShaders_can_draw = 0;
RetroShaders_u_dist_x = 0;
RetroShaders_u_dist_y = 0;
RetroShaders_u_pixel_scale_x = 0;
RetroShaders_u_pixel_scale_y = 0;
RetroShaders_SaturationBrightness_can_draw = 0;
RetroShaders_Saturation_amount = 0;
RetroShaders_Brightness_amount = 0;
RetroShaders_Scanlines_can_draw = 0;
RetroShaders_Scanlines_line_height = 0;
RetroShaders_Bloom_can_draw = 0;
RetroShaders_Blur_can_draw = 0;
shd_SaturationBrightness_IS_COMPILED = shader_is_compiled(shd_SaturationBrightness);
shd_ScanLines01_IS_COMPILED = shader_is_compiled(shd_ScanLines01);
shd_Bloom01_IS_COMPILED = shader_is_compiled(shd_Bloom01);
shd_Blur01_IS_COMPILED = shader_is_compiled(shd_Blur01);
if (global.RetroShaders_IS_LIVE && shaders_are_supported() && (shd_SaturationBrightness_IS_COMPILED || shd_ScanLines01_IS_COMPILED || shd_Bloom01_IS_COMPILED || shd_Blur01_IS_COMPILED))
{
    RetroShaders_CAN_USE = 1;
    GEE = instance_create(0, 0, GraphicsEffectsEditor);
}
else
{
    RetroShaders_CAN_USE = 0;
}
show_debug_message("Surface_Create() END. " + string(current_time - _START_TIME));
show_debug_message("");
