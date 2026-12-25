CamZoom_test1();
if (RetroShaders_can_draw)
{
    var _srf1 = surface_create(application_surface_w, application_surface_h);
    if (RetroShaders_SaturationBrightness_can_draw)
    {
        surface_set_target(_srf1);
        draw_clear_alpha(c_black, 0);
        shader_set(shd_SaturationBrightness);
        shader_set_uniform_f(shader_get_uniform(shd_SaturationBrightness, "u_saturation"), RetroShaders_Saturation_amount);
        shader_set_uniform_f(shader_get_uniform(shd_SaturationBrightness, "u_brightness"), RetroShaders_Brightness_amount);
        shader_set_uniform_f(shader_get_uniform(shd_SaturationBrightness, "u_effect_type"), 1);
        draw_surface(application_surface, 0, 0);
        shader_reset();
        surface_reset_target();
        surface_copy(application_surface, 0, 0, _srf1);
    }
    if (RetroShaders_Scanlines_can_draw)
    {
        surface_set_target(_srf1);
        draw_clear_alpha(c_black, 0);
        shader_set(shd_ScanLines01);
        shader_set_uniform_f(shader_get_uniform(shd_ScanLines01, "u_texture_w"), application_surface_w);
        shader_set_uniform_f(shader_get_uniform(shd_ScanLines01, "u_texture_h"), application_surface_h);
        shader_set_uniform_f(shader_get_uniform(shd_ScanLines01, "u_line_brightness"), ds_grid_get(GEE.dg_Scanlines, GEE.Scanlines_EDIT, 5));
        shader_set_uniform_f(shader_get_uniform(shd_ScanLines01, "u_line_height"), RetroShaders_Scanlines_line_height);
        draw_surface(application_surface, 0, 0);
        shader_reset();
        surface_reset_target();
        surface_copy(application_surface, 0, 0, _srf1);
    }
    if (RetroShaders_Bloom_can_draw)
    {
        surface_set_target(_srf1);
        draw_clear_alpha(c_black, 0);
        shader_set(shd_Bloom01);
        texture_set_stage(shader_get_sampler_index(shd_Bloom01, "u_texture"), surface_get_texture(application_surface));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_texture_w"), application_surface_w);
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_texture_h"), application_surface_h);
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_dist_x"), RetroShaders_u_dist_x);
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_dist_y"), RetroShaders_u_dist_y);
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_a"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_A, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_b"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_B, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_c"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_C, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_d"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_D, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_e"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_E, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_f"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_F, 5));
        shader_set_uniform_f(shader_get_uniform(shd_Bloom01, "u_g"), ds_grid_get(GEE.dg_Bloom, GEE.Bloom_G, 5));
        draw_surface(application_surface, 0, 0);
        shader_reset();
        surface_reset_target();
        surface_copy(application_surface, 0, 0, _srf1);
    }
    var _srf_blur;
    if (RetroShaders_Blur_can_draw)
    {
        _srf_blur = surface_create(application_surface_w, application_surface_h);
        var _TEXTURE = surface_get_texture(application_surface);
        surface_set_target(_srf_blur);
        draw_clear_alpha(c_black, 0);
        shader_set(shd_Blur01);
        texture_set_stage(shader_get_sampler_index(shd_Blur01, "u_texture"), _TEXTURE);
        shader_set_uniform_f(shader_get_uniform(shd_Blur01, "u_texel_size"), texture_get_texel_width(_TEXTURE), texture_get_texel_height(_TEXTURE));
        shader_set_uniform_f(shader_get_uniform(shd_Blur01, "u_pixel_scale"), RetroShaders_u_pixel_scale_x, RetroShaders_u_pixel_scale_y);
        draw_surface(application_surface, 0, 0);
        shader_reset();
        surface_reset_target();
    }
    draw_surface(application_surface, 0, 0);
    if (RetroShaders_Blur_can_draw)
    {
        draw_surface_ext(_srf_blur, 0, 0, 1, 1, 0, c_white, ds_grid_get(GEE.dg_Blur, GEE.Blur_EDIT, 5));
        surface_free(_srf_blur);
    }
    surface_free(_srf1);
}
else if (!global.application_surface_draw_enable_state)
{
    draw_surface(application_surface, 0, 0);
}
