if (global.RetroShaders_enabled)
{
    surface_resize(application_surface, 480 * global.RetroShaders_surface_scale, 270 * global.RetroShaders_surface_scale);
}
else
{
    surface_resize(application_surface, 480, 270);
}
