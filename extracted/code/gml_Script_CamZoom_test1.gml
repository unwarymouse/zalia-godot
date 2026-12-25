if (global.CamZoom1_state && room_is_type("A"))
{
    var _scale = min(floor(display_get_width() / 480), floor(display_get_height() / 270));
    var _MIN1 = 4;
    if (_scale < _MIN1 || g.WindowScale_scale < _MIN1)
    {
        exit;
    }
    var _W1 = 480 * _scale;
    var _H1 = 270 * _scale;
    var _SCALE0 = 0.8888888888888888;
    var _SCALE1 = 1 + (1 - _SCALE0);
    var _w = _W1 * _SCALE1;
    var _h = _H1 * _SCALE1;
    global.application_surface_draw_enable_state = 0;
    application_surface_draw_enable(global.application_surface_draw_enable_state);
    if (surface_get_width(application_surface) < _W1)
    {
        surface_resize(application_surface, _W1, _H1);
    }
    var _xl = -((_w / 2) - (_W1 / 2));
    _xl += ((viewXC() - global.pc.x) * _scale * _SCALE1);
    _xl = clamp(_xl, _W1 - _w, 0);
    var _yt = round(_H1 - _h);
    var _SURF1 = surface_create(_W1, _H1);
    surface_set_target(_SURF1);
    draw_clear_alpha(c_black, 0);
    draw_surface_stretched(application_surface, _xl, _yt, _w, _h);
    surface_reset_target();
    surface_copy(application_surface, 0, 0, _SURF1);
    surface_free(_SURF1);
}
